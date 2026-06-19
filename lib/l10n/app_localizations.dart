import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Shero Ear'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A live listening console for hosting, joining, routing, and monitoring remote audio sessions.'**
  String get appSubtitle;

  /// No description provided for @hostSessionLabel.
  ///
  /// In en, this message translates to:
  /// **'Host Nearby Session'**
  String get hostSessionLabel;

  /// No description provided for @hostSessionDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a local listening session, publish a pairing code, and wait for the second phone.'**
  String get hostSessionDesc;

  /// No description provided for @joinSessionLabel.
  ///
  /// In en, this message translates to:
  /// **'Join Existing Session'**
  String get joinSessionLabel;

  /// No description provided for @joinSessionDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect to a host over the local network using IP, port, and pairing code.'**
  String get joinSessionDesc;

  /// No description provided for @permissionsPending.
  ///
  /// In en, this message translates to:
  /// **'Permissions Pending'**
  String get permissionsPending;

  /// No description provided for @permissionsReady.
  ///
  /// In en, this message translates to:
  /// **'Permissions Ready'**
  String get permissionsReady;

  /// No description provided for @permissionsNeeded.
  ///
  /// In en, this message translates to:
  /// **'Permissions Needed'**
  String get permissionsNeeded;

  /// No description provided for @permissionsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionsSectionTitle;

  /// No description provided for @permissionMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get permissionMicrophone;

  /// No description provided for @permissionBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get permissionBluetooth;

  /// No description provided for @permissionLocalDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Local Discovery'**
  String get permissionLocalDiscovery;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get languageArabic;

  /// No description provided for @routesLabel.
  ///
  /// In en, this message translates to:
  /// **'Routes'**
  String get routesLabel;

  /// No description provided for @draftLabel.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draftLabel;

  /// No description provided for @systemReadinessTitle.
  ///
  /// In en, this message translates to:
  /// **'System Readiness'**
  String get systemReadinessTitle;

  /// No description provided for @systemReadinessDesc.
  ///
  /// In en, this message translates to:
  /// **'Check permissions, active route options, and launch the session path that fits your setup.'**
  String get systemReadinessDesc;

  /// No description provided for @systemReadinessAction.
  ///
  /// In en, this message translates to:
  /// **'Review Setup'**
  String get systemReadinessAction;

  /// No description provided for @bluetoothOutputLabel.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Listening'**
  String get bluetoothOutputLabel;

  /// No description provided for @bluetoothOutputDesc.
  ///
  /// In en, this message translates to:
  /// **'Prepare the app as a receiver with Bluetooth headset output and routing controls.'**
  String get bluetoothOutputDesc;

  /// No description provided for @grantPermissions.
  ///
  /// In en, this message translates to:
  /// **'Grant Permissions'**
  String get grantPermissions;

  /// No description provided for @sessionNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Session Name'**
  String get sessionNameLabel;

  /// No description provided for @sessionNameHint.
  ///
  /// In en, this message translates to:
  /// **'Main hall monitoring'**
  String get sessionNameHint;

  /// No description provided for @hostIP.
  ///
  /// In en, this message translates to:
  /// **'Host IP'**
  String get hostIP;

  /// No description provided for @port.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port;

  /// No description provided for @pairingCode.
  ///
  /// In en, this message translates to:
  /// **'Pairing Code'**
  String get pairingCode;

  /// No description provided for @pairCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Pairing Code copied to clipboard'**
  String get pairCodeCopied;

  /// No description provided for @relayServerUrl.
  ///
  /// In en, this message translates to:
  /// **'Relay Server URL'**
  String get relayServerUrl;

  /// No description provided for @remoteRelayLabel.
  ///
  /// In en, this message translates to:
  /// **'Remote Relay'**
  String get remoteRelayLabel;

  /// No description provided for @remoteSessionId.
  ///
  /// In en, this message translates to:
  /// **'Remote Session ID'**
  String get remoteSessionId;

  /// No description provided for @remoteSessionCopied.
  ///
  /// In en, this message translates to:
  /// **'Remote session ID copied'**
  String get remoteSessionCopied;

  /// No description provided for @detectedOutputsLabel.
  ///
  /// In en, this message translates to:
  /// **'Detected Output Devices'**
  String get detectedOutputsLabel;

  /// No description provided for @detectedOutputsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No dedicated output devices are visible yet. Connect a headset and refresh.'**
  String get detectedOutputsEmpty;

  /// No description provided for @refreshOutputsLabel.
  ///
  /// In en, this message translates to:
  /// **'Refresh Outputs'**
  String get refreshOutputsLabel;

  /// No description provided for @setupHostTitle.
  ///
  /// In en, this message translates to:
  /// **'Host Session'**
  String get setupHostTitle;

  /// No description provided for @setupJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Session'**
  String get setupJoinTitle;

  /// No description provided for @localPairingDraft.
  ///
  /// In en, this message translates to:
  /// **'Local Pairing Draft'**
  String get localPairingDraft;

  /// No description provided for @shareCodeInstruct.
  ///
  /// In en, this message translates to:
  /// **'Share the host IP, port, and code with the second phone. Tap to copy.'**
  String get shareCodeInstruct;

  /// No description provided for @enterCodeInstruct.
  ///
  /// In en, this message translates to:
  /// **'Ask the host for the credentials.'**
  String get enterCodeInstruct;

  /// No description provided for @roleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get roleLabel;

  /// No description provided for @roleSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get roleSender;

  /// No description provided for @roleSenderDesc.
  ///
  /// In en, this message translates to:
  /// **'Capture and transmit live voice from this device.'**
  String get roleSenderDesc;

  /// No description provided for @roleReceiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get roleReceiver;

  /// No description provided for @roleReceiverDesc.
  ///
  /// In en, this message translates to:
  /// **'Listen to the live voice broadcasted from the host.'**
  String get roleReceiverDesc;

  /// No description provided for @roleDuplex.
  ///
  /// In en, this message translates to:
  /// **'Duplex'**
  String get roleDuplex;

  /// No description provided for @roleDuplexDesc.
  ///
  /// In en, this message translates to:
  /// **'Prepare this device for two-way talkback and intercom expansion.'**
  String get roleDuplexDesc;

  /// No description provided for @connectionModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Connection Strategy'**
  String get connectionModeLabel;

  /// No description provided for @audioRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Output Route'**
  String get audioRouteLabel;

  /// No description provided for @latencyProfileLabel.
  ///
  /// In en, this message translates to:
  /// **'Latency Profile'**
  String get latencyProfileLabel;

  /// No description provided for @runtimeOptions.
  ///
  /// In en, this message translates to:
  /// **'Runtime Options'**
  String get runtimeOptions;

  /// No description provided for @noiseReduction.
  ///
  /// In en, this message translates to:
  /// **'Noise Reduction'**
  String get noiseReduction;

  /// No description provided for @noiseReductionDesc.
  ///
  /// In en, this message translates to:
  /// **'Prepare the native engine for spoken-word listening scenarios.'**
  String get noiseReductionDesc;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics Overlay'**
  String get diagnostics;

  /// No description provided for @diagnosticsDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep transport, route, and session health visible during testing.'**
  String get diagnosticsDesc;

  /// No description provided for @recordingFallback.
  ///
  /// In en, this message translates to:
  /// **'Recording Fallback'**
  String get recordingFallback;

  /// No description provided for @recordingFallbackDesc.
  ///
  /// In en, this message translates to:
  /// **'Reserve optional trigger and recording flows for later.'**
  String get recordingFallbackDesc;

  /// No description provided for @startBtn.
  ///
  /// In en, this message translates to:
  /// **'Start Session'**
  String get startBtn;

  /// No description provided for @stopBtn.
  ///
  /// In en, this message translates to:
  /// **'End Session'**
  String get stopBtn;

  /// No description provided for @cancelBtn.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelBtn;

  /// No description provided for @joinValidationError.
  ///
  /// In en, this message translates to:
  /// **'Provide a valid host address, port, and pairing code.'**
  String get joinValidationError;

  /// No description provided for @permissionsBlockingError.
  ///
  /// In en, this message translates to:
  /// **'Grant microphone, Bluetooth, notification, and nearby Wi-Fi permissions first.'**
  String get permissionsBlockingError;

  /// No description provided for @liveSessionActive.
  ///
  /// In en, this message translates to:
  /// **'Live Session Active'**
  String get liveSessionActive;

  /// No description provided for @waitingForRemote.
  ///
  /// In en, this message translates to:
  /// **'Waiting for remote peer...'**
  String get waitingForRemote;

  /// No description provided for @phaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Phase'**
  String get phaseLabel;

  /// No description provided for @routeLabel.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get routeLabel;

  /// No description provided for @bridgeConfigurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Bridge Configuration'**
  String get bridgeConfigurationTitle;

  /// No description provided for @bridgeHostLabel.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get bridgeHostLabel;

  /// No description provided for @bridgePortLabel.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get bridgePortLabel;

  /// No description provided for @bridgePairingLabel.
  ///
  /// In en, this message translates to:
  /// **'Pairing'**
  String get bridgePairingLabel;

  /// No description provided for @noNetworkActivity.
  ///
  /// In en, this message translates to:
  /// **'No network activity yet.'**
  String get noNetworkActivity;

  /// No description provided for @quickRoutesLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick Route Switching'**
  String get quickRoutesLabel;

  /// No description provided for @tapToPulse.
  ///
  /// In en, this message translates to:
  /// **'Audio active'**
  String get tapToPulse;

  /// No description provided for @sessionLogs.
  ///
  /// In en, this message translates to:
  /// **'Session Logs'**
  String get sessionLogs;

  /// No description provided for @bluetoothAssistTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Assist'**
  String get bluetoothAssistTitle;

  /// No description provided for @bluetoothAssistDesc.
  ///
  /// In en, this message translates to:
  /// **'Use Bluetooth as the output target for a headset, speaker, or car kit without entering any network fields.'**
  String get bluetoothAssistDesc;

  /// No description provided for @bluetoothDirectTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Direct'**
  String get bluetoothDirectTitle;

  /// No description provided for @bluetoothDirectDesc.
  ///
  /// In en, this message translates to:
  /// **'Prepare the app for a paired-device Bluetooth workflow. Select the paired device, align the roles, and keep fallback options ready.'**
  String get bluetoothDirectDesc;

  /// No description provided for @bluetoothDirectWarning.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Direct between two phones is platform-limited on Android. The app stages the workflow and falls back cleanly when a universal audio profile is unavailable.'**
  String get bluetoothDirectWarning;

  /// No description provided for @bluetoothReadyDevicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Paired Bluetooth Devices'**
  String get bluetoothReadyDevicesLabel;

  /// No description provided for @bluetoothReadyDevicesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No paired Bluetooth devices are visible yet. Open Bluetooth settings, pair the device you want, then refresh here.'**
  String get bluetoothReadyDevicesEmpty;

  /// No description provided for @bluetoothOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Bluetooth Settings'**
  String get bluetoothOpenSettings;

  /// No description provided for @bluetoothRefreshDevices.
  ///
  /// In en, this message translates to:
  /// **'Refresh Bluetooth'**
  String get bluetoothRefreshDevices;

  /// No description provided for @connectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectedLabel;

  /// No description provided for @audioCapableLabel.
  ///
  /// In en, this message translates to:
  /// **'Audio ready'**
  String get audioCapableLabel;

  /// No description provided for @genericDeviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Generic profile'**
  String get genericDeviceLabel;

  /// No description provided for @wifiDirectTitle.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi Direct Setup'**
  String get wifiDirectTitle;

  /// No description provided for @wifiDirectDesc.
  ///
  /// In en, this message translates to:
  /// **'This mode stages nearby device discovery without asking for a host IP up front.'**
  String get wifiDirectDesc;

  /// No description provided for @wifiDirectNoIp.
  ///
  /// In en, this message translates to:
  /// **'No manual IP or relay fields are required in Wi-Fi Direct mode.'**
  String get wifiDirectNoIp;

  /// No description provided for @hearingConsoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Hearing Console'**
  String get hearingConsoleTitle;

  /// No description provided for @hearingConsoleDesc.
  ///
  /// In en, this message translates to:
  /// **'Tune gain, speech focus, and a 5-band listening profile based on what actually helps in a hall, classroom, or remote monitoring scenario.'**
  String get hearingConsoleDesc;

  /// No description provided for @masterGainLabel.
  ///
  /// In en, this message translates to:
  /// **'Master Gain'**
  String get masterGainLabel;

  /// No description provided for @voiceFocusLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice Focus'**
  String get voiceFocusLabel;

  /// No description provided for @voiceFocusDesc.
  ///
  /// In en, this message translates to:
  /// **'Bias the listening profile toward spoken voice clarity instead of flat monitoring.'**
  String get voiceFocusDesc;

  /// No description provided for @quickPresetLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick Preset'**
  String get quickPresetLabel;

  /// No description provided for @equalizerLabel.
  ///
  /// In en, this message translates to:
  /// **'5-Band Equalizer'**
  String get equalizerLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
