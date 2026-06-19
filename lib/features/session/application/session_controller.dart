import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sharoobi/l10n/app_localizations.dart';

import '../../../core/domain/app_snapshot.dart';
import '../../../core/domain/audio_route.dart';
import '../../../core/domain/audio_output_device.dart';
import '../../../core/domain/bluetooth_device.dart';
import '../../../core/domain/connection_mode.dart';
import '../../../core/domain/latency_profile.dart';
import '../../../core/domain/session_configuration.dart';
import '../../../core/domain/session_role.dart';
import '../../../core/permissions/permission_snapshot.dart';
import '../../../core/permissions/shero_ear_permission_service.dart';
import '../../../core/platform/shero_ear_platform.dart';
import '../../realtime/domain/realtime_session_snapshot.dart';
import '../../realtime/infrastructure/lan_audio_session_service.dart';
import '../../session/domain/session_stage.dart';
import '../../signaling/domain/session_handshake_bundle.dart';
import '../../signaling/infrastructure/in_memory_signaling_skeleton.dart';

class SessionController extends ChangeNotifier {
  SessionController({
    SheroEarPlatform? platform,
    SheroEarPermissionService? permissionService,
    InMemorySignalingSkeleton? signalingSkeleton,
    LanAudioSessionService? lanAudioSessionService,
  }) : _platform = platform ?? SheroEarPlatform(),
       _permissionService = permissionService ?? SheroEarPermissionService(),
       _signalingSkeleton = signalingSkeleton ?? InMemorySignalingSkeleton(),
       _lanAudioSessionService =
           lanAudioSessionService ?? LanAudioSessionService(),
       _configuration = SessionConfiguration.initial(),
       _snapshot = AppSnapshot.initial(),
       _permissions = PermissionSnapshot.initial(),
       _availableRoutes = List.unmodifiable(AudioRoute.values),
       _outputDevices = const [],
       _bluetoothDevices = const [],
       _stage = SessionStage.home,
       _realtimeSnapshot = RealtimeSessionSnapshot.initial();

  final SheroEarPlatform _platform;
  final SheroEarPermissionService _permissionService;
  final InMemorySignalingSkeleton _signalingSkeleton;
  final LanAudioSessionService _lanAudioSessionService;

  SessionConfiguration _configuration;
  AppSnapshot _snapshot;
  PermissionSnapshot _permissions;
  List<AudioRoute> _availableRoutes;
  List<AudioOutputDevice> _outputDevices;
  List<BluetoothDevice> _bluetoothDevices;
  SessionStage _stage;
  RealtimeSessionSnapshot _realtimeSnapshot;
  SessionHandshakeBundle? _handshakeBundle;

  String _joinHost = '';
  String _joinPort = '0';
  String _joinCode = '';
  String _joinSessionId = '';
  String _remoteBridgeUrl = 'ws://127.0.0.1:8080/ws';
  String? _selectedBluetoothDeviceId;

  bool _busy = false;
  String? _errorMessage;
  StreamSubscription<AppSnapshot>? _platformSubscription;
  StreamSubscription<RealtimeSessionSnapshot>? _realtimeSubscription;

  SessionConfiguration get configuration => _configuration;
  AppSnapshot get snapshot => _snapshot;
  PermissionSnapshot get permissions => _permissions;
  List<AudioRoute> get availableRoutes => _availableRoutes;
  List<AudioOutputDevice> get outputDevices => _outputDevices;
  List<BluetoothDevice> get bluetoothDevices => _bluetoothDevices;
  SessionStage get stage => _stage;
  RealtimeSessionSnapshot get realtimeSnapshot => _realtimeSnapshot;
  SessionHandshakeBundle? get handshakeBundle => _handshakeBundle;
  String get joinHost => _joinHost;
  String get joinPort => _joinPort;
  String get joinCode => _joinCode;
  String get joinSessionId => _joinSessionId;
  String get remoteBridgeUrl => _remoteBridgeUrl;
  String? get selectedBluetoothDeviceId => _selectedBluetoothDeviceId;
  BluetoothDevice? get selectedBluetoothDevice {
    final selectedId = _selectedBluetoothDeviceId;
    if (selectedId == null) {
      return null;
    }
    for (final device in _bluetoothDevices) {
      if (device.id == selectedId) {
        return device;
      }
    }
    return null;
  }

  bool get busy => _busy;
  String? get errorMessage => _errorMessage;
  bool get usesRemoteRelay =>
      _configuration.connectionMode == ConnectionMode.remoteRelay;
  bool get usesLocalNetworkBridge =>
      _configuration.connectionMode == ConnectionMode.localWifi;
  bool get usesWifiDirect =>
      _configuration.connectionMode == ConnectionMode.wifiDirect;
  bool get usesBluetoothAssist =>
      _configuration.connectionMode == ConnectionMode.bluetoothAssist;
  bool get usesBluetoothDirect =>
      _configuration.connectionMode ==
      ConnectionMode.bluetoothDirectExperimental;
  bool get usesBluetoothMode => usesBluetoothAssist || usesBluetoothDirect;
  bool get permissionsReadyForCurrentMode {
    final bluetoothReady =
        _permissions.bluetoothConnectGranted ||
        _permissions.bluetoothScanGranted ||
        _permissions.locationGranted;
    final localDiscoveryReady =
        _permissions.nearbyWifiGranted || _permissions.locationGranted;

    if (!_permissions.microphoneGranted || !_permissions.notificationsGranted) {
      return false;
    }
    if (usesBluetoothMode) {
      return bluetoothReady;
    }
    if (usesRemoteRelay) {
      return true;
    }
    if (usesWifiDirect || usesLocalNetworkBridge) {
      return localDiscoveryReady;
    }
    return bluetoothReady && localDiscoveryReady;
  }

  Future<void> bootstrap() async {
    _platformSubscription ??= _platform.watchSnapshots().listen((event) {
      _snapshot = event;
      notifyListeners();
    });
    _realtimeSubscription ??= _lanAudioSessionService.watchState().listen((
      event,
    ) {
      _realtimeSnapshot = event;
      if (event.phase == RealtimePhase.connected ||
          event.phase == RealtimePhase.hosting ||
          event.phase == RealtimePhase.connecting ||
          event.phase == RealtimePhase.negotiating) {
        _stage = SessionStage.live;
      }
      notifyListeners();
    });

    await _runBusyAction(() async {
      _snapshot = await _platform.initialize();
      _permissions = await _permissionService.getSnapshot();
      await refreshRoutes(notify: false);
      await refreshBluetoothDevices(notify: false);
      _refreshDraft();
    });
  }

  void goHome() {
    _stage = SessionStage.home;
    _errorMessage = null;
    notifyListeners();
  }

  void beginHosting() {
    _stage = SessionStage.hostSetup;
    _configuration = _configuration.copyWith(role: SessionRole.sender);
    _refreshDraft();
    notifyListeners();
  }

  void beginJoining() {
    _stage = SessionStage.joinSetup;
    _configuration = _configuration.copyWith(role: SessionRole.receiver);
    _joinCode = '';
    _joinSessionId = '';
    _refreshDraft();
    notifyListeners();
  }

  void openDeviceHub() {
    _stage = SessionStage.deviceHub;
    notifyListeners();
  }

  void openAudioLab() {
    _stage = SessionStage.audioLab;
    notifyListeners();
  }

  void updateRole(SessionRole role) {
    _configuration = _configuration.copyWith(role: role);
    _refreshDraft();
    notifyListeners();
  }

  void updateConnectionMode(ConnectionMode mode) {
    final nextRoute = switch (mode) {
      ConnectionMode.bluetoothAssist ||
      ConnectionMode.bluetoothDirectExperimental => _preferredBluetoothRoute(),
      _ => _configuration.audioRoute,
    };
    _configuration = _configuration.copyWith(
      connectionMode: mode,
      audioRoute: nextRoute,
    );
    _refreshDraft();
    notifyListeners();
  }

  void updateAudioRoute(AudioRoute route) {
    _configuration = _configuration.copyWith(audioRoute: route);
    notifyListeners();
  }

  void updateLatencyProfile(LatencyProfile profile) {
    _configuration = _configuration.copyWith(latencyProfile: profile);
    notifyListeners();
  }

  void updateSessionName(String value) {
    _configuration = _configuration.copyWith(sessionName: value);
    _refreshDraft();
    notifyListeners();
  }

  void toggleNoiseReduction(bool value) {
    _configuration = _configuration.copyWith(enableNoiseReduction: value);
    notifyListeners();
  }

  void toggleDiagnosticsOverlay(bool value) {
    _configuration = _configuration.copyWith(enableDiagnosticsOverlay: value);
    notifyListeners();
  }

  void toggleRecordingFallback(bool value) {
    _configuration = _configuration.copyWith(allowRecordingFallback: value);
    notifyListeners();
  }

  Future<void> setMasterGain(double value) async {
    _configuration = _configuration.copyWith(
      hearingEnhancement: _configuration.hearingEnhancement.copyWith(
        masterGainDb: value,
      ),
    );
    notifyListeners();
    await _pushHearingEnhancement();
  }

  Future<void> setVoiceFocus(bool value) async {
    _configuration = _configuration.copyWith(
      hearingEnhancement: _configuration.hearingEnhancement.copyWith(
        voiceFocusEnabled: value,
      ),
    );
    notifyListeners();
    await _pushHearingEnhancement();
  }

  Future<void> setQuickProfile(String key) async {
    _configuration = _configuration.copyWith(
      hearingEnhancement: _configuration.hearingEnhancement.copyWith(
        quickProfileKey: key,
        eqBandGains: _profileBandsFor(key),
      ),
    );
    notifyListeners();
    await _pushHearingEnhancement();
  }

  Future<void> setEqBand(int index, double value) async {
    final gains = List<double>.from(
      _configuration.hearingEnhancement.eqBandGains,
    );
    if (index < 0 || index >= gains.length) {
      return;
    }
    gains[index] = value;
    _configuration = _configuration.copyWith(
      hearingEnhancement: _configuration.hearingEnhancement.copyWith(
        eqBandGains: gains,
        quickProfileKey: 'custom',
      ),
    );
    notifyListeners();
    await _pushHearingEnhancement();
  }

  void updateJoinHost(String value) {
    _joinHost = value.trim();
    notifyListeners();
  }

  void updateJoinPort(String value) {
    _joinPort = value.trim();
    notifyListeners();
  }

  void updateJoinCode(String value) {
    _joinCode = value.trim();
    notifyListeners();
  }

  void updateJoinSessionId(String value) {
    _joinSessionId = value.trim();
    notifyListeners();
  }

  void updateRemoteBridgeUrl(String value) {
    _remoteBridgeUrl = value.trim();
    notifyListeners();
  }

  void selectBluetoothDevice(String? value) {
    _selectedBluetoothDeviceId = value;
    notifyListeners();
  }

  Future<void> requestPermissions() async {
    await _runBusyAction(() async {
      _permissions = await _permissionService.requestAll();
      await refreshRoutes(notify: false);
      await refreshBluetoothDevices(notify: false);
    });
  }

  Future<void> startHostSession() async {
    if (!_ensurePermissionsReady()) return;

    await _runBusyAction(() async {
      _refreshDraft();
      _snapshot = await _platform.startSession(_configuration);
      if (usesBluetoothAssist) {
        await _lanAudioSessionService.activateBluetoothAssist(
          configuration: _configuration,
          draft: _handshakeBundle!,
          targetDeviceName: selectedBluetoothDevice?.name,
        );
      } else if (usesBluetoothDirect) {
        await _lanAudioSessionService.stageBluetoothDirect(
          configuration: _configuration,
          draft: _handshakeBundle!,
          targetDeviceName: selectedBluetoothDevice?.name,
        );
      } else if (usesWifiDirect) {
        await _lanAudioSessionService.stageWifiDirect(
          configuration: _configuration,
          draft: _handshakeBundle!,
        );
      } else if (usesRemoteRelay) {
        await _lanAudioSessionService.hostRemote(
          _configuration,
          _handshakeBundle!,
          serverUrl: _remoteBridgeUrl,
        );
      } else {
        await _lanAudioSessionService.host(_configuration, _handshakeBundle!);
      }
    });
  }

  Future<void> startJoinSession(AppLocalizations l10n) async {
    if (!_ensurePermissionsReady()) return;

    await _runBusyAction(() async {
      _refreshDraft();
      _snapshot = await _platform.startSession(_configuration);
      if (usesBluetoothAssist) {
        await _lanAudioSessionService.activateBluetoothAssist(
          configuration: _configuration,
          draft: _handshakeBundle!,
          targetDeviceName: selectedBluetoothDevice?.name,
        );
      } else if (usesBluetoothDirect) {
        await _lanAudioSessionService.stageBluetoothDirect(
          configuration: _configuration,
          draft: _handshakeBundle!,
          targetDeviceName: selectedBluetoothDevice?.name,
        );
      } else if (usesWifiDirect) {
        await _lanAudioSessionService.stageWifiDirect(
          configuration: _configuration,
          draft: _handshakeBundle!,
        );
      } else if (usesRemoteRelay) {
        if (_remoteBridgeUrl.isEmpty ||
            _joinSessionId.isEmpty ||
            _joinCode.isEmpty) {
          throw StateError(l10n.joinValidationError);
        }
        await _lanAudioSessionService.joinRemote(
          configuration: _configuration,
          draft: _handshakeBundle!,
          serverUrl: _remoteBridgeUrl,
          sessionId: _joinSessionId,
          pairingCode: _joinCode,
        );
      } else {
        final port = int.tryParse(_joinPort);
        if (_joinHost.isEmpty ||
            port == null ||
            port <= 0 ||
            _joinCode.isEmpty) {
          throw StateError(l10n.joinValidationError);
        }
        await _lanAudioSessionService.join(
          configuration: _configuration,
          draft: _handshakeBundle!,
          hostAddress: _joinHost,
          hostPort: port,
          pairingCode: _joinCode,
        );
      }
    });
  }

  Future<void> stopSession() async {
    await _runBusyAction(() async {
      await _lanAudioSessionService.stop();
      _snapshot = await _platform.stopSession();
      _realtimeSnapshot = RealtimeSessionSnapshot.initial();
      _stage = SessionStage.home;
    });
  }

  Future<void> applyAudioRoute(AudioRoute route) async {
    updateAudioRoute(route);
    await _runBusyAction(() async {
      _snapshot = await _platform.setAudioRoute(route);
      await refreshRoutes(notify: false);
    });
  }

  Future<void> refreshRoutes({bool notify = true}) async {
    final routeKeys = await _platform.getAvailableRoutes();
    _availableRoutes = _mapAvailableRoutes(routeKeys);
    _outputDevices = await _platform.getRouteDevices();
    if (notify) {
      notifyListeners();
    }
  }

  Future<void> refreshBluetoothDevices({bool notify = true}) async {
    _bluetoothDevices = await _platform.getBluetoothDevices();
    if (_bluetoothDevices.isNotEmpty) {
      final hasSelected =
          _selectedBluetoothDeviceId != null &&
          _bluetoothDevices.any(
            (device) => device.id == _selectedBluetoothDeviceId,
          );
      if (!hasSelected) {
        final connectedDevice = _bluetoothDevices.where(
          (device) => device.isConnected,
        );
        _selectedBluetoothDeviceId = connectedDevice.isNotEmpty
            ? connectedDevice.first.id
            : _bluetoothDevices.first.id;
      }
    } else {
      _selectedBluetoothDeviceId = null;
    }
    if (notify) {
      notifyListeners();
    }
  }

  Future<void> openBluetoothSettings() async {
    await _platform.openBluetoothSettings();
  }

  Future<void> _pushHearingEnhancement() async {
    if (!_snapshot.serviceInitialized) {
      return;
    }
    await _runBusyAction(() async {
      _snapshot = await _platform.setHearingEnhancement(
        _configuration.hearingEnhancement.toMap(),
      );
    });
  }

  Future<void> swapRole() async {
    final nextRole = switch (_configuration.role) {
      SessionRole.sender => SessionRole.receiver,
      SessionRole.receiver => SessionRole.sender,
      SessionRole.duplex => SessionRole.sender,
    };
    _configuration = _configuration.copyWith(role: nextRole);
    _refreshDraft();

    await _runBusyAction(() async {
      _snapshot = await _platform.swapRole(nextRole);
    });
  }

  bool _ensurePermissionsReady() {
    if (permissionsReadyForCurrentMode) {
      return true;
    }
    _errorMessage = null;
    notifyListeners();
    return false;
  }

  bool ensurePermissionsReadyForUi(AppLocalizations l10n) {
    if (permissionsReadyForCurrentMode) {
      return true;
    }
    _errorMessage = l10n.permissionsBlockingError;
    notifyListeners();
    return false;
  }

  void _refreshDraft() {
    _handshakeBundle = _signalingSkeleton.createDraft(_configuration);
  }

  Future<void> _runBusyAction(Future<void> Function() action) async {
    _busy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
    } catch (error) {
      _errorMessage = '$error';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  List<AudioRoute> _mapAvailableRoutes(List<String> routeKeys) {
    if (routeKeys.isEmpty) {
      return List.unmodifiable(AudioRoute.values);
    }

    final mapped = routeKeys.map(audioRouteFromKey).toSet().toList();
    mapped.sort(
      (a, b) =>
          AudioRoute.values.indexOf(a).compareTo(AudioRoute.values.indexOf(b)),
    );
    return List.unmodifiable(mapped);
  }

  AudioRoute _preferredBluetoothRoute() {
    if (_availableRoutes.contains(AudioRoute.bluetoothHeadset)) {
      return AudioRoute.bluetoothHeadset;
    }
    if (_availableRoutes.contains(AudioRoute.phoneSpeaker)) {
      return AudioRoute.phoneSpeaker;
    }
    return _configuration.audioRoute;
  }

  List<double> _profileBandsFor(String key) {
    switch (key) {
      case 'flat':
        return [0, 0, 0, 0, 0];
      case 'speech_boost':
        return [-2, 1, 4, 5, 2];
      case 'presence':
        return [-3, 0, 3, 6, 3];
      case 'warm':
        return [2, 3, 1, -1, -2];
      default:
        return List<double>.from(_configuration.hearingEnhancement.eqBandGains);
    }
  }

  @override
  void dispose() {
    _platformSubscription?.cancel();
    _realtimeSubscription?.cancel();
    _lanAudioSessionService.stop();
    super.dispose();
  }
}
