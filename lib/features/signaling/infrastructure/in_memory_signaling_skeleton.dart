import 'dart:math';

import '../../../core/domain/session_configuration.dart';
import '../domain/session_handshake_bundle.dart';
import '../domain/signal_envelope.dart';

class InMemorySignalingSkeleton {
  final Map<String, List<SignalEnvelope>> _signalsBySession = {};
  final Random _random = Random.secure();

  SessionHandshakeBundle createDraft(SessionConfiguration configuration) {
    final pairingCode = List.generate(6, (_) => _random.nextInt(10)).join();
    final sessionId = _randomToken(prefix: 'ses');
    final endpointId = _randomToken(prefix: 'node');

    _signalsBySession.putIfAbsent(sessionId, () => []);

    return SessionHandshakeBundle(
      sessionId: sessionId,
      pairingCode: pairingCode,
      endpointId: endpointId,
      role: configuration.role,
      connectionMode: configuration.connectionMode,
      createdAt: DateTime.now(),
    );
  }

  void appendSignal(SignalEnvelope envelope) {
    _signalsBySession.putIfAbsent(envelope.sessionId, () => []).add(envelope);
  }

  List<SignalEnvelope> getSignals(String sessionId) {
    return List.unmodifiable(_signalsBySession[sessionId] ?? const []);
  }

  String _randomToken({required String prefix}) {
    final value = List.generate(
      8,
      (_) => _random.nextInt(36).toRadixString(36),
    ).join();
    return '$prefix-$value';
  }
}
