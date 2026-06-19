// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Shero Ear';

  @override
  String get appSubtitle =>
      'A live listening console for hosting, joining, routing, and monitoring remote audio sessions.';

  @override
  String get hostSessionLabel => 'Host Nearby Session';

  @override
  String get hostSessionDesc =>
      'Create a local listening session, publish a pairing code, and wait for the second phone.';

  @override
  String get joinSessionLabel => 'Join Existing Session';

  @override
  String get joinSessionDesc =>
      'Connect to a host over the local network using IP, port, and pairing code.';

  @override
  String get permissionsPending => 'Permissions Pending';

  @override
  String get permissionsReady => 'Permissions Ready';

  @override
  String get permissionsNeeded => 'Permissions Needed';

  @override
  String get permissionsSectionTitle => 'Permissions';

  @override
  String get permissionMicrophone => 'Microphone';

  @override
  String get permissionBluetooth => 'Bluetooth';

  @override
  String get permissionLocalDiscovery => 'Local Discovery';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get routesLabel => 'Routes';

  @override
  String get draftLabel => 'Draft';

  @override
  String get systemReadinessTitle => 'System Readiness';

  @override
  String get systemReadinessDesc =>
      'Check permissions, active route options, and launch the session path that fits your setup.';

  @override
  String get systemReadinessAction => 'Review Setup';

  @override
  String get bluetoothOutputLabel => 'Bluetooth Listening';

  @override
  String get bluetoothOutputDesc =>
      'Prepare the app as a receiver with Bluetooth headset output and routing controls.';

  @override
  String get grantPermissions => 'Grant Permissions';

  @override
  String get sessionNameLabel => 'Session Name';

  @override
  String get sessionNameHint => 'Main hall monitoring';

  @override
  String get hostIP => 'Host IP';

  @override
  String get port => 'Port';

  @override
  String get pairingCode => 'Pairing Code';

  @override
  String get pairCodeCopied => 'Pairing Code copied to clipboard';

  @override
  String get relayServerUrl => 'Relay Server URL';

  @override
  String get remoteRelayLabel => 'Remote Relay';

  @override
  String get remoteSessionId => 'Remote Session ID';

  @override
  String get remoteSessionCopied => 'Remote session ID copied';

  @override
  String get detectedOutputsLabel => 'Detected Output Devices';

  @override
  String get detectedOutputsEmpty =>
      'No dedicated output devices are visible yet. Connect a headset and refresh.';

  @override
  String get refreshOutputsLabel => 'Refresh Outputs';

  @override
  String get setupHostTitle => 'Host Session';

  @override
  String get setupJoinTitle => 'Join Session';

  @override
  String get localPairingDraft => 'Local Pairing Draft';

  @override
  String get shareCodeInstruct =>
      'Share the host IP, port, and code with the second phone. Tap to copy.';

  @override
  String get enterCodeInstruct => 'Ask the host for the credentials.';

  @override
  String get roleLabel => 'Role';

  @override
  String get roleSender => 'Sender';

  @override
  String get roleSenderDesc =>
      'Capture and transmit live voice from this device.';

  @override
  String get roleReceiver => 'Receiver';

  @override
  String get roleReceiverDesc =>
      'Listen to the live voice broadcasted from the host.';

  @override
  String get roleDuplex => 'Duplex';

  @override
  String get roleDuplexDesc =>
      'Prepare this device for two-way talkback and intercom expansion.';

  @override
  String get connectionModeLabel => 'Connection Strategy';

  @override
  String get audioRouteLabel => 'Preferred Output Route';

  @override
  String get latencyProfileLabel => 'Latency Profile';

  @override
  String get runtimeOptions => 'Runtime Options';

  @override
  String get noiseReduction => 'Noise Reduction';

  @override
  String get noiseReductionDesc =>
      'Prepare the native engine for spoken-word listening scenarios.';

  @override
  String get diagnostics => 'Diagnostics Overlay';

  @override
  String get diagnosticsDesc =>
      'Keep transport, route, and session health visible during testing.';

  @override
  String get recordingFallback => 'Recording Fallback';

  @override
  String get recordingFallbackDesc =>
      'Reserve optional trigger and recording flows for later.';

  @override
  String get startBtn => 'Start Session';

  @override
  String get stopBtn => 'End Session';

  @override
  String get cancelBtn => 'Cancel';

  @override
  String get joinValidationError =>
      'Provide a valid host address, port, and pairing code.';

  @override
  String get permissionsBlockingError =>
      'Grant microphone, Bluetooth, notification, and nearby Wi-Fi permissions first.';

  @override
  String get liveSessionActive => 'Live Session Active';

  @override
  String get waitingForRemote => 'Waiting for remote peer...';

  @override
  String get phaseLabel => 'Phase';

  @override
  String get routeLabel => 'Route';

  @override
  String get bridgeConfigurationTitle => 'Bridge Configuration';

  @override
  String get bridgeHostLabel => 'Host';

  @override
  String get bridgePortLabel => 'Port';

  @override
  String get bridgePairingLabel => 'Pairing';

  @override
  String get noNetworkActivity => 'No network activity yet.';

  @override
  String get quickRoutesLabel => 'Quick Route Switching';

  @override
  String get tapToPulse => 'Audio active';

  @override
  String get sessionLogs => 'Session Logs';

  @override
  String get bluetoothAssistTitle => 'Bluetooth Assist';

  @override
  String get bluetoothAssistDesc =>
      'Use Bluetooth as the output target for a headset, speaker, or car kit without entering any network fields.';

  @override
  String get bluetoothDirectTitle => 'Bluetooth Direct';

  @override
  String get bluetoothDirectDesc =>
      'Prepare the app for a paired-device Bluetooth workflow. Select the paired device, align the roles, and keep fallback options ready.';

  @override
  String get bluetoothDirectWarning =>
      'Bluetooth Direct between two phones is platform-limited on Android. The app stages the workflow and falls back cleanly when a universal audio profile is unavailable.';

  @override
  String get bluetoothReadyDevicesLabel => 'Paired Bluetooth Devices';

  @override
  String get bluetoothReadyDevicesEmpty =>
      'No paired Bluetooth devices are visible yet. Open Bluetooth settings, pair the device you want, then refresh here.';

  @override
  String get bluetoothOpenSettings => 'Open Bluetooth Settings';

  @override
  String get bluetoothRefreshDevices => 'Refresh Bluetooth';

  @override
  String get connectedLabel => 'Connected';

  @override
  String get audioCapableLabel => 'Audio ready';

  @override
  String get genericDeviceLabel => 'Generic profile';

  @override
  String get wifiDirectTitle => 'Wi-Fi Direct Setup';

  @override
  String get wifiDirectDesc =>
      'This mode stages nearby device discovery without asking for a host IP up front.';

  @override
  String get wifiDirectNoIp =>
      'No manual IP or relay fields are required in Wi-Fi Direct mode.';

  @override
  String get hearingConsoleTitle => 'Hearing Console';

  @override
  String get hearingConsoleDesc =>
      'Tune gain, speech focus, and a 5-band listening profile based on what actually helps in a hall, classroom, or remote monitoring scenario.';

  @override
  String get masterGainLabel => 'Master Gain';

  @override
  String get voiceFocusLabel => 'Voice Focus';

  @override
  String get voiceFocusDesc =>
      'Bias the listening profile toward spoken voice clarity instead of flat monitoring.';

  @override
  String get quickPresetLabel => 'Quick Preset';

  @override
  String get equalizerLabel => '5-Band Equalizer';
}
