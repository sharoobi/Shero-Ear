import 'dart:convert';
import 'dart:io';

void main(List<String> args) async {
  final host = _readArg(args, '--host') ?? '0.0.0.0';
  final port = int.tryParse(_readArg(args, '--port') ?? '') ?? 8080;
  final relay = _SignalBridgeServer();
  final server = await HttpServer.bind(host, port);

  server.listen((request) async {
    if (request.uri.path == '/health') {
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'status': 'ok', 'rooms': relay.roomCount}));
      await request.response.close();
      return;
    }

    if (request.uri.path == '/rooms') {
      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'rooms': relay.roomSummaries}));
      await request.response.close();
      return;
    }

    if (request.uri.path == '/ws') {
      final socket = await WebSocketTransformer.upgrade(request);
      relay.attach(socket);
      return;
    }

    request.response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.text
      ..write('Shero Ear Signal Bridge');
    await request.response.close();
  });

  stdout.writeln('Shero Ear signal bridge listening on ws://$host:$port/ws');
}

String? _readArg(List<String> args, String key) {
  final index = args.indexOf(key);
  if (index == -1 || index + 1 >= args.length) {
    return null;
  }
  return args[index + 1];
}

class _SignalBridgeServer {
  final Map<String, _Room> _rooms = {};
  final Map<WebSocket, _ConnectionContext> _connections = {};

  int get roomCount => _rooms.length;
  List<Map<String, Object?>> get roomSummaries => _rooms.values
      .map(
        (room) => {
          'sessionId': room.sessionId,
          'pairingCode': room.pairingCode,
          'hostConnected': room.host != null,
          'joinerConnected': room.joiner != null,
        },
      )
      .toList(growable: false);

  void attach(WebSocket socket) {
    socket.listen(
      (dynamic event) {
        if (event is! String) {
          return;
        }

        final payload = jsonDecode(event) as Map<String, dynamic>;
        _handle(socket, payload);
      },
      onDone: () => _detach(socket),
      onError: (_) => _detach(socket),
    );
  }

  void _handle(WebSocket socket, Map<String, dynamic> payload) {
    final type = payload['type'] as String? ?? '';

    switch (type) {
      case 'register_host':
        final sessionId = '${payload['sessionId'] ?? ''}';
        final pairingCode = '${payload['pairingCode'] ?? ''}';
        if (sessionId.isEmpty || pairingCode.isEmpty) {
          _send(socket, {'type': 'error', 'reason': 'invalid_host_payload'});
          return;
        }

        final room = _rooms.putIfAbsent(
          sessionId,
          () => _Room(sessionId: sessionId, pairingCode: pairingCode),
        );
        room.pairingCode = pairingCode;
        room.host = socket;
        _connections[socket] = _ConnectionContext(sessionId: sessionId, isHost: true);
        _send(socket, {
          'type': 'host_registered',
          'sessionId': sessionId,
          'pairingCode': pairingCode,
        });
        return;
      case 'join_session':
        final sessionId = '${payload['sessionId'] ?? ''}';
        final pairingCode = '${payload['pairingCode'] ?? ''}';
        final room = _rooms[sessionId];
        if (room == null) {
          _send(socket, {'type': 'error', 'reason': 'session_not_found'});
          return;
        }
        if (room.host == null) {
          _send(socket, {'type': 'error', 'reason': 'host_not_ready'});
          return;
        }
        if (room.pairingCode != pairingCode) {
          _send(socket, {'type': 'error', 'reason': 'invalid_pairing_code'});
          return;
        }

        room.joiner = socket;
        _connections[socket] = _ConnectionContext(sessionId: sessionId, isHost: false);
        _send(socket, {
          'type': 'join_accepted',
          'sessionId': sessionId,
          'pairingCode': pairingCode,
        });
        _send(room.host!, {
          'type': 'joiner_connected',
          'sessionId': sessionId,
          'pairingCode': pairingCode,
        });
        return;
      case 'offer':
      case 'answer':
      case 'ice':
      case 'error':
        final context = _connections[socket];
        if (context == null) {
          _send(socket, {'type': 'error', 'reason': 'unregistered_client'});
          return;
        }
        final room = _rooms[context.sessionId];
        if (room == null) {
          _send(socket, {'type': 'error', 'reason': 'session_not_found'});
          return;
        }
        final peer = context.isHost ? room.joiner : room.host;
        if (peer == null) {
          _send(socket, {'type': 'error', 'reason': 'peer_not_ready'});
          return;
        }
        _send(peer, payload);
        return;
      default:
        _send(socket, {'type': 'error', 'reason': 'unsupported_message'});
        return;
    }
  }

  void _detach(WebSocket socket) {
    final context = _connections.remove(socket);
    if (context == null) {
      return;
    }

    final room = _rooms[context.sessionId];
    if (room == null) {
      return;
    }

    if (context.isHost) {
      room.host = null;
      if (room.joiner != null) {
        _send(room.joiner!, {'type': 'peer_left'});
      }
    } else {
      room.joiner = null;
      if (room.host != null) {
        _send(room.host!, {'type': 'peer_left'});
      }
    }

    if (room.host == null && room.joiner == null) {
      _rooms.remove(context.sessionId);
    }
  }

  void _send(WebSocket socket, Map<String, Object?> payload) {
    socket.add(jsonEncode(payload));
  }
}

class _Room {
  _Room({required this.sessionId, required this.pairingCode});

  final String sessionId;
  String pairingCode;
  WebSocket? host;
  WebSocket? joiner;
}

class _ConnectionContext {
  const _ConnectionContext({required this.sessionId, required this.isHost});

  final String sessionId;
  final bool isHost;
}
