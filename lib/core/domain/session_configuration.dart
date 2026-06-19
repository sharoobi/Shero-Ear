import 'audio_route.dart';
import 'connection_mode.dart';
import 'hearing_enhancement_settings.dart';
import 'latency_profile.dart';
import 'session_role.dart';

class SessionConfiguration {
  const SessionConfiguration({
    required this.role,
    required this.connectionMode,
    required this.audioRoute,
    required this.latencyProfile,
    required this.sessionName,
    required this.enableNoiseReduction,
    required this.enableDiagnosticsOverlay,
    required this.allowRecordingFallback,
    required this.hearingEnhancement,
  });

  final SessionRole role;
  final ConnectionMode connectionMode;
  final AudioRoute audioRoute;
  final LatencyProfile latencyProfile;
  final String sessionName;
  final bool enableNoiseReduction;
  final bool enableDiagnosticsOverlay;
  final bool allowRecordingFallback;
  final HearingEnhancementSettings hearingEnhancement;

  SessionConfiguration copyWith({
    SessionRole? role,
    ConnectionMode? connectionMode,
    AudioRoute? audioRoute,
    LatencyProfile? latencyProfile,
    String? sessionName,
    bool? enableNoiseReduction,
    bool? enableDiagnosticsOverlay,
    bool? allowRecordingFallback,
    HearingEnhancementSettings? hearingEnhancement,
  }) {
    return SessionConfiguration(
      role: role ?? this.role,
      connectionMode: connectionMode ?? this.connectionMode,
      audioRoute: audioRoute ?? this.audioRoute,
      latencyProfile: latencyProfile ?? this.latencyProfile,
      sessionName: sessionName ?? this.sessionName,
      enableNoiseReduction: enableNoiseReduction ?? this.enableNoiseReduction,
      enableDiagnosticsOverlay:
          enableDiagnosticsOverlay ?? this.enableDiagnosticsOverlay,
      allowRecordingFallback:
          allowRecordingFallback ?? this.allowRecordingFallback,
      hearingEnhancement: hearingEnhancement ?? this.hearingEnhancement,
    );
  }

  factory SessionConfiguration.initial() {
    return SessionConfiguration(
      role: SessionRole.receiver,
      connectionMode: ConnectionMode.localWifi,
      audioRoute: AudioRoute.bluetoothHeadset,
      latencyProfile: LatencyProfile.adaptive,
      sessionName: 'Main hall monitoring',
      enableNoiseReduction: true,
      enableDiagnosticsOverlay: true,
      allowRecordingFallback: false,
      hearingEnhancement: HearingEnhancementSettings.initial(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'role': role.key,
      'connectionMode': connectionMode.key,
      'audioRoute': audioRoute.key,
      'latencyProfile': latencyProfile.key,
      'sessionName': sessionName,
      'enableNoiseReduction': enableNoiseReduction,
      'enableDiagnosticsOverlay': enableDiagnosticsOverlay,
      'allowRecordingFallback': allowRecordingFallback,
      'hearingEnhancement': hearingEnhancement.toMap(),
    };
  }
}
