import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../../core/domain/session_configuration.dart';
import '../../../core/domain/session_role.dart';
import '../../realtime/domain/realtime_session_snapshot.dart';
import '../../signaling/domain/session_handshake_bundle.dart';

class LanAudioSessionService {
  final _stateController =
      StreamController<RealtimeSessionSnapshot>.broadcast();
  RealtimeSessionSnapshot _snapshot = RealtimeSessionSnapshot.initial();

  HttpServer? _server;
  WebSocket? _socket;
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  SessionConfiguration? _activeConfiguration;
  SessionHandshakeBundle? _activeDraft;
  bool _usesRemoteRelay = false;

  Stream<RealtimeSessionSnapshot> watchState() => _stateController.stream;

  RealtimeSessionSnapshot get snapshot => _snapshot;

  Future<void> host(
    SessionConfiguration configuration,
    SessionHandshakeBundle draft,
  ) async {
    await stop();
    _activeConfiguration = configuration;
    _activeDraft = draft;
    _usesRemoteRelay = false;

    final address = await _resolveLanAddress();
    _server = await HttpServer.bind(InternetAddress.anyIPv4, 0, shared: false);
    _server!
        .transform(WebSocketTransformer())
        .listen(
          _handleHostSocket,
          onError: (Object error) => _emitFailure('Host socket error: $error'),
        );

    _emit(
      _snapshot.copyWith(
        phase: RealtimePhase.hosting,
        sessionId: draft.sessionId,
        pairingCode: draft.pairingCode,
        hostAddress: address,
        hostPort: _server!.port,
        logs: [
          ..._snapshot.logs,
          'Hosting session on $address:${_server!.port}',
          'Waiting for joiner with pairing code ${draft.pairingCode}',
        ],
        errorMessage: null,
        remoteDescription: 'Waiting for remote peer',
      ),
    );
  }

  Future<void> hostRemote(
    SessionConfiguration configuration,
    SessionHandshakeBundle draft, {
    required String serverUrl,
  }) async {
    await stop();
    _activeConfiguration = configuration;
    _activeDraft = draft;
    _usesRemoteRelay = true;

    _emit(
      _snapshot.copyWith(
        phase: RealtimePhase.connecting,
        sessionId: draft.sessionId,
        pairingCode: draft.pairingCode,
        hostAddress: serverUrl,
        logs: [..._snapshot.logs, 'Connecting to remote relay $serverUrl'],
        errorMessage: null,
        remoteDescription: 'Registering host with remote relay',
      ),
    );

    final socket = await WebSocket.connect(serverUrl);
    _attachSocket(socket);
    _send({
      'type': 'register_host',
      'sessionId': draft.sessionId,
      'pairingCode': draft.pairingCode,
      'endpointId': draft.endpointId,
      'role': configuration.role.key,
      'connectionMode': configuration.connectionMode.key,
    });
  }

  Future<void> join({
    required SessionConfiguration configuration,
    required SessionHandshakeBundle draft,
    required String hostAddress,
    required int hostPort,
    required String pairingCode,
  }) async {
    await stop();
    _activeConfiguration = configuration;
    _activeDraft = draft;
    _usesRemoteRelay = false;

    _emit(
      _snapshot.copyWith(
        phase: RealtimePhase.connecting,
        sessionId: draft.sessionId,
        pairingCode: pairingCode,
        hostAddress: hostAddress,
        hostPort: hostPort,
        logs: [
          ..._snapshot.logs,
          'Connecting to ws://$hostAddress:$hostPort',
          ...await _networkWarningsFor(hostAddress),
        ],
        errorMessage: null,
        remoteDescription: 'Connecting to host',
      ),
    );

    final socket = await WebSocket.connect('ws://$hostAddress:$hostPort');
    _attachSocket(socket);
    _send({
      'type': 'join',
      'pairingCode': pairingCode,
      'endpointId': draft.endpointId,
      'role': configuration.role.key,
    });
    await _ensurePeerConnection(configuration);
  }

  Future<void> joinRemote({
    required SessionConfiguration configuration,
    required SessionHandshakeBundle draft,
    required String serverUrl,
    required String sessionId,
    required String pairingCode,
  }) async {
    await stop();
    _activeConfiguration = configuration;
    _activeDraft = draft;
    _usesRemoteRelay = true;

    _emit(
      _snapshot.copyWith(
        phase: RealtimePhase.connecting,
        sessionId: sessionId,
        pairingCode: pairingCode,
        hostAddress: serverUrl,
        logs: [..._snapshot.logs, 'Connecting to remote relay $serverUrl'],
        errorMessage: null,
        remoteDescription: 'Connecting to host through remote relay',
      ),
    );

    final socket = await WebSocket.connect(serverUrl);
    _attachSocket(socket);
    _send({
      'type': 'join_session',
      'sessionId': sessionId,
      'pairingCode': pairingCode,
      'endpointId': draft.endpointId,
      'role': configuration.role.key,
      'connectionMode': configuration.connectionMode.key,
    });
  }

  Future<void> activateBluetoothAssist({
    required SessionConfiguration configuration,
    required SessionHandshakeBundle draft,
    String? targetDeviceName,
  }) async {
    await stop();
    _activeConfiguration = configuration;
    _activeDraft = draft;
    _usesRemoteRelay = false;

    final roleMessage = switch (configuration.role) {
      SessionRole.sender => 'Microphone capture is armed for Bluetooth output.',
      SessionRole.receiver => 'Receiver mode is ready for Bluetooth playback.',
      SessionRole.duplex =>
        'Duplex preparation is active for Bluetooth talkback.',
    };

    _emit(
      _snapshot.copyWith(
        phase: RealtimePhase.connected,
        sessionId: draft.sessionId,
        pairingCode: draft.pairingCode,
        hostAddress: targetDeviceName ?? 'Bluetooth audio route',
        logs: [
          ..._snapshot.logs,
          'Bluetooth assist mode active',
          roleMessage,
          if (targetDeviceName != null)
            'Selected Bluetooth target: $targetDeviceName',
          'Use quick route switching to move between headset, speaker, and earpiece.',
        ],
        errorMessage: null,
        remoteDescription: targetDeviceName == null
            ? 'Bluetooth listening mode is active. Pair or connect a headset to continue.'
            : 'Bluetooth route prepared for $targetDeviceName.',
      ),
    );
  }

  Future<void> stageBluetoothDirect({
    required SessionConfiguration configuration,
    required SessionHandshakeBundle draft,
    String? targetDeviceName,
  }) async {
    await stop();
    _activeConfiguration = configuration;
    _activeDraft = draft;
    _usesRemoteRelay = false;

    _emit(
      _snapshot.copyWith(
        phase: RealtimePhase.connecting,
        sessionId: draft.sessionId,
        pairingCode: draft.pairingCode,
        hostAddress: targetDeviceName ?? 'Bluetooth direct pairing',
        logs: [
          ..._snapshot.logs,
          'Bluetooth Direct experimental mode staged',
          if (targetDeviceName != null)
            'Selected paired device: $targetDeviceName',
          'Android does not expose a universal phone-to-phone audio profile for apps.',
          'Use this mode to prepare paired-device workflows, role selection, and fallback handling.',
        ],
        errorMessage: null,
        remoteDescription:
            'Bluetooth Direct is staged. Complete system pairing, then validate the route and role on both devices.',
      ),
    );
  }

  Future<void> stageWifiDirect({
    required SessionConfiguration configuration,
    required SessionHandshakeBundle draft,
  }) async {
    await stop();
    _activeConfiguration = configuration;
    _activeDraft = draft;
    _usesRemoteRelay = false;

    _emit(
      _snapshot.copyWith(
        phase: RealtimePhase.connecting,
        sessionId: draft.sessionId,
        pairingCode: draft.pairingCode,
        hostAddress: 'Wi-Fi Direct',
        logs: [
          ..._snapshot.logs,
          'Wi-Fi Direct staging active',
          'Prepare the nearby devices without requiring a router or manual host entry.',
          'Complete the system discovery flow, then continue with route validation.',
        ],
        errorMessage: null,
        remoteDescription:
            'Wi-Fi Direct staging is active. Complete discovery and keep both devices nearby.',
      ),
    );
  }

  Future<void> stop() async {
    await _socket?.close();
    _socket = null;
    await _server?.close(force: true);
    _server = null;
    await _peerConnection?.close();
    _peerConnection = null;
    await _localStream?.dispose();
    _localStream = null;
    _activeConfiguration = null;
    _activeDraft = null;
    _usesRemoteRelay = false;
    _emit(RealtimeSessionSnapshot.initial());
  }

  Future<void> _handleHostSocket(WebSocket socket) async {
    _attachSocket(socket);
    _emit(
      _snapshot.copyWith(
        phase: RealtimePhase.negotiating,
        logs: [..._snapshot.logs, 'Joiner socket connected'],
        remoteDescription: 'Joiner connected',
      ),
    );
  }

  void _attachSocket(WebSocket socket) {
    _socket?.close();
    _socket = socket;
    socket.listen(
      (dynamic event) {
        if (event is String) {
          unawaited(_handleMessage(jsonDecode(event) as Map<String, dynamic>));
        }
      },
      onDone: () {
        _emit(
          _snapshot.copyWith(
            phase: RealtimePhase.idle,
            logs: [..._snapshot.logs, 'Socket closed'],
            remoteDescription: _usesRemoteRelay
                ? 'Relay connection closed'
                : 'Peer disconnected',
          ),
        );
      },
      onError: (Object error) => _emitFailure('Socket error: $error'),
    );
  }

  Future<void> _handleMessage(Map<String, dynamic> message) async {
    final type = message['type'] as String? ?? '';
    final configuration = _activeConfiguration;
    final draft = _activeDraft;
    if (configuration == null || draft == null) {
      _emitFailure('Session state is not initialized.');
      return;
    }

    switch (type) {
      case 'host_registered':
        _emit(
          _snapshot.copyWith(
            phase: RealtimePhase.hosting,
            sessionId: '${message['sessionId'] ?? draft.sessionId}',
            pairingCode: '${message['pairingCode'] ?? draft.pairingCode}',
            logs: [..._snapshot.logs, 'Remote host registered'],
            remoteDescription: 'Waiting for remote joiner through relay',
          ),
        );
        return;
      case 'joiner_connected':
        await _ensurePeerConnection(configuration);
        await _createAndSendOffer();
        return;
      case 'join_accepted':
        await _ensurePeerConnection(configuration);
        _emit(
          _snapshot.copyWith(
            phase: RealtimePhase.negotiating,
            sessionId: '${message['sessionId'] ?? draft.sessionId}',
            pairingCode: '${message['pairingCode'] ?? draft.pairingCode}',
            logs: [..._snapshot.logs, 'Relay accepted join request'],
            remoteDescription: 'Awaiting remote offer',
          ),
        );
        return;
      case 'join':
        if (message['pairingCode'] != draft.pairingCode) {
          _send({'type': 'error', 'reason': 'invalid_pairing_code'});
          _emitFailure('Joiner supplied an invalid pairing code.');
          return;
        }
        await _ensurePeerConnection(configuration);
        await _createAndSendOffer();
        return;
      case 'offer':
        await _ensurePeerConnection(configuration);
        await _peerConnection!.setRemoteDescription(
          RTCSessionDescription(message['sdp'] as String, 'offer'),
        );
        final answer = await _peerConnection!.createAnswer({});
        await _peerConnection!.setLocalDescription(answer);
        _send({'type': 'answer', 'sdp': answer.sdp});
        _emit(
          _snapshot.copyWith(
            phase: RealtimePhase.negotiating,
            logs: [..._snapshot.logs, 'Remote offer accepted'],
            remoteDescription: 'Answer created',
          ),
        );
        return;
      case 'answer':
        await _peerConnection!.setRemoteDescription(
          RTCSessionDescription(message['sdp'] as String, 'answer'),
        );
        _emit(
          _snapshot.copyWith(
            phase: RealtimePhase.negotiating,
            logs: [..._snapshot.logs, 'Remote answer applied'],
            remoteDescription: 'Awaiting ICE and media',
          ),
        );
        return;
      case 'ice':
        final candidate = RTCIceCandidate(
          message['candidate'] as String?,
          message['sdpMid'] as String?,
          message['sdpMLineIndex'] as int?,
        );
        await _peerConnection?.addCandidate(candidate);
        return;
      case 'peer_left':
        _emit(
          _snapshot.copyWith(
            phase: RealtimePhase.idle,
            logs: [..._snapshot.logs, 'Remote peer left the session'],
            remoteDescription: 'Remote peer disconnected',
          ),
        );
        return;
      case 'error':
        _emitFailure('Remote signaling error: ${message['reason']}');
        return;
    }
  }

  Future<void> _ensurePeerConnection(SessionConfiguration configuration) async {
    if (_peerConnection != null) {
      return;
    }

    final pc = await createPeerConnection({
      'sdpSemantics': 'unified-plan',
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
        {'urls': 'stun:stun1.l.google.com:19302'},
        {'urls': 'stun:stun.services.mozilla.com'},
      ],
    });

    pc.onIceCandidate = (RTCIceCandidate candidate) {
      if (candidate.candidate == null) {
        return;
      }
      _send({
        'type': 'ice',
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      });
    };

    pc.onConnectionState = (RTCPeerConnectionState state) {
      final connected =
          state == RTCPeerConnectionState.RTCPeerConnectionStateConnected;
      final failed =
          state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          state == RTCPeerConnectionState.RTCPeerConnectionStateDisconnected;
      _emit(
        _snapshot.copyWith(
          phase: connected
              ? RealtimePhase.connected
              : failed
              ? RealtimePhase.failed
              : _snapshot.phase,
          logs: [
            ..._snapshot.logs,
            'Peer state: $state',
            if (failed)
              _usesRemoteRelay
                  ? 'ICE/media path failed. Signaling is up, but a valid TURN relay is still required for cross-network audio.'
                  : 'ICE/media path failed. Devices may not share the same local network, or a TURN relay is required.',
          ],
          remoteDescription: connected
              ? 'Live media path established'
              : failed
              ? (_usesRemoteRelay
                    ? 'Signaling reached the relay, but media failed. Add a real TURN server for cross-network audio.'
                    : 'Connection negotiation failed. Keep both phones on the same Wi-Fi, or switch to relay with TURN.')
              : _snapshot.remoteDescription,
          errorMessage: failed
              ? (_usesRemoteRelay
                    ? 'Media relay unavailable without TURN.'
                    : 'ICE failed between devices on the current network path.')
              : _snapshot.errorMessage,
        ),
      );
    };

    pc.onTrack = (RTCTrackEvent event) {
      _emit(
        _snapshot.copyWith(
          phase: RealtimePhase.connected,
          logs: [
            ..._snapshot.logs,
            'Remote ${event.track.kind} track received',
          ],
          remoteDescription: 'Receiving remote audio track',
        ),
      );
    };

    if (configuration.role == SessionRole.receiver) {
      await pc.addTransceiver(
        kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
        init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly),
      );
    } else {
      _localStream = await navigator.mediaDevices.getUserMedia({
        'audio': {
          'echoCancellation': true,
          'noiseSuppression': configuration.enableNoiseReduction,
          'autoGainControl': true,
        },
        'video': false,
      });
      for (final track in _localStream!.getAudioTracks()) {
        await pc.addTrack(track, _localStream!);
      }
    }

    _peerConnection = pc;
  }

  Future<void> _createAndSendOffer() async {
    final offer = await _peerConnection!.createOffer({
      'offerToReceiveAudio': true,
      'offerToReceiveVideo': false,
    });
    await _peerConnection!.setLocalDescription(offer);
    _send({'type': 'offer', 'sdp': offer.sdp});
    _emit(
      _snapshot.copyWith(
        phase: RealtimePhase.negotiating,
        logs: [..._snapshot.logs, 'Local offer created'],
        remoteDescription: 'Offer sent to remote peer',
      ),
    );
  }

  void _send(Map<String, Object?> data) {
    _socket?.add(jsonEncode(data));
  }

  Future<String> _resolveLanAddress() async {
    final interfaces = await NetworkInterface.list(
      includeLoopback: false,
      type: InternetAddressType.IPv4,
    );
    for (final interface in interfaces) {
      for (final address in interface.addresses) {
        if (_isPrivateIpv4(address.address)) {
          return address.address;
        }
      }
    }
    return '127.0.0.1';
  }

  bool _isPrivateIpv4(String value) {
    return value.startsWith('10.') ||
        value.startsWith('192.168.') ||
        RegExp(r'^172\.(1[6-9]|2\d|3[0-1])\.').hasMatch(value);
  }

  Future<List<String>> _networkWarningsFor(String hostAddress) async {
    final parsed = InternetAddress.tryParse(hostAddress);
    if (parsed == null || parsed.type != InternetAddressType.IPv4) {
      return const [];
    }

    final interfaces = await NetworkInterface.list(
      includeLoopback: false,
      type: InternetAddressType.IPv4,
    );
    final localAddresses = interfaces
        .expand((interface) => interface.addresses)
        .map((address) => address.address)
        .where(_isPrivateIpv4)
        .toList(growable: false);

    if (localAddresses.isEmpty) {
      return const [];
    }

    final same24 = localAddresses.any(
      (address) => _same24Subnet(address, hostAddress),
    );
    if (same24) {
      return const [];
    }

    return [
      'Host $hostAddress does not match the current /24 local subnet. Direct local Wi-Fi may fail without a relay.',
    ];
  }

  bool _same24Subnet(String left, String right) {
    final leftParts = left.split('.');
    final rightParts = right.split('.');
    if (leftParts.length != 4 || rightParts.length != 4) {
      return false;
    }
    return leftParts[0] == rightParts[0] &&
        leftParts[1] == rightParts[1] &&
        leftParts[2] == rightParts[2];
  }

  void _emit(RealtimeSessionSnapshot next) {
    _snapshot = next;
    _stateController.add(_snapshot);
  }

  void _emitFailure(String message) {
    _emit(
      _snapshot.copyWith(
        phase: RealtimePhase.failed,
        logs: [..._snapshot.logs, message],
        errorMessage: message,
        remoteDescription: 'Session failed',
      ),
    );
  }
}
