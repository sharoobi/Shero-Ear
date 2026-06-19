import '../../../core/domain/connection_mode.dart';
import '../../../core/domain/session_role.dart';

class SessionHandshakeBundle {
  const SessionHandshakeBundle({
    required this.sessionId,
    required this.pairingCode,
    required this.endpointId,
    required this.role,
    required this.connectionMode,
    required this.createdAt,
  });

  final String sessionId;
  final String pairingCode;
  final String endpointId;
  final SessionRole role;
  final ConnectionMode connectionMode;
  final DateTime createdAt;
}
