import 'audio_route.dart';
import 'connection_mode.dart';
import 'session_role.dart';

class AppSnapshot {
  const AppSnapshot({
    required this.serviceRunning,
    required this.serviceInitialized,
    required this.role,
    required this.connectionMode,
    required this.audioRoute,
    required this.latencyLabel,
    required this.statusMessage,
    required this.diagnostics,
  });

  final bool serviceRunning;
  final bool serviceInitialized;
  final SessionRole role;
  final ConnectionMode connectionMode;
  final AudioRoute audioRoute;
  final String latencyLabel;
  final String statusMessage;
  final Map<String, String> diagnostics;

  factory AppSnapshot.initial() {
    return const AppSnapshot(
      serviceRunning: false,
      serviceInitialized: false,
      role: SessionRole.receiver,
      connectionMode: ConnectionMode.localWifi,
      audioRoute: AudioRoute.phoneSpeaker,
      latencyLabel: 'Adaptive',
      statusMessage: 'Service idle',
      diagnostics: {
        'engine': 'Not initialized',
        'transport': 'Not connected',
        'route': 'Phone speaker',
        'session': 'Waiting',
      },
    );
  }

  factory AppSnapshot.fromMap(Map<dynamic, dynamic> map) {
    final diagnostics = <String, String>{};
    final rawDiagnostics = map['diagnostics'];
    if (rawDiagnostics is Map) {
      for (final entry in rawDiagnostics.entries) {
        diagnostics['${entry.key}'] = '${entry.value}';
      }
    }

    return AppSnapshot(
      serviceRunning: map['serviceRunning'] == true,
      serviceInitialized: map['serviceInitialized'] == true,
      role: sessionRoleFromKey('${map['role'] ?? SessionRole.receiver.key}'),
      connectionMode: connectionModeFromKey(
        '${map['connectionMode'] ?? ConnectionMode.localWifi.key}',
      ),
      audioRoute: audioRouteFromKey(
        '${map['audioRoute'] ?? AudioRoute.phoneSpeaker.key}',
      ),
      latencyLabel: '${map['latencyLabel'] ?? 'Adaptive'}',
      statusMessage: '${map['statusMessage'] ?? 'Service idle'}',
      diagnostics: diagnostics.isEmpty
          ? const {
              'engine': 'Unknown',
              'transport': 'Unknown',
              'route': 'Unknown',
              'session': 'Unknown',
            }
          : diagnostics,
    );
  }
}
