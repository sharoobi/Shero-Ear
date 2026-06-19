enum SignalEnvelopeType { offer, answer, ice, heartbeat, renegotiate }

class SignalEnvelope {
  const SignalEnvelope({
    required this.type,
    required this.sessionId,
    required this.senderId,
    required this.payload,
    required this.timestamp,
  });

  final SignalEnvelopeType type;
  final String sessionId;
  final String senderId;
  final Map<String, Object?> payload;
  final DateTime timestamp;
}
