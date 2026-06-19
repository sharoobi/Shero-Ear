enum RealtimePhase { idle, hosting, connecting, negotiating, connected, failed }

class RealtimeSessionSnapshot {
  const RealtimeSessionSnapshot({
    required this.phase,
    required this.sessionId,
    required this.pairingCode,
    required this.hostAddress,
    required this.hostPort,
    required this.logs,
    required this.errorMessage,
    required this.remoteDescription,
  });

  final RealtimePhase phase;
  final String? sessionId;
  final String? pairingCode;
  final String? hostAddress;
  final int? hostPort;
  final List<String> logs;
  final String? errorMessage;
  final String remoteDescription;

  factory RealtimeSessionSnapshot.initial() {
    return const RealtimeSessionSnapshot(
      phase: RealtimePhase.idle,
      sessionId: null,
      pairingCode: null,
      hostAddress: null,
      hostPort: null,
      logs: [],
      errorMessage: null,
      remoteDescription: 'No peer connected yet',
    );
  }

  RealtimeSessionSnapshot copyWith({
    RealtimePhase? phase,
    String? sessionId,
    String? pairingCode,
    String? hostAddress,
    int? hostPort,
    List<String>? logs,
    String? errorMessage,
    String? remoteDescription,
  }) {
    return RealtimeSessionSnapshot(
      phase: phase ?? this.phase,
      sessionId: sessionId ?? this.sessionId,
      pairingCode: pairingCode ?? this.pairingCode,
      hostAddress: hostAddress ?? this.hostAddress,
      hostPort: hostPort ?? this.hostPort,
      logs: logs ?? this.logs,
      errorMessage: errorMessage,
      remoteDescription: remoteDescription ?? this.remoteDescription,
    );
  }
}
