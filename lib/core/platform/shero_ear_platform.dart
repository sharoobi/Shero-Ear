import 'dart:async';

import 'package:flutter/services.dart';

import '../domain/app_snapshot.dart';
import '../domain/bluetooth_device.dart';
import '../domain/audio_output_device.dart';
import '../domain/audio_route.dart';
import '../domain/session_configuration.dart';
import '../domain/session_role.dart';

class SheroEarPlatform {
  SheroEarPlatform();

  static const MethodChannel _methodChannel = MethodChannel(
    'shero_ear/platform',
  );
  static const EventChannel _eventChannel = EventChannel('shero_ear/events');

  Stream<AppSnapshot>? _snapshotStream;

  Future<AppSnapshot> initialize() async {
    final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
      'initialize',
    );
    return AppSnapshot.fromMap(result ?? <dynamic, dynamic>{});
  }

  Future<AppSnapshot> startSession(SessionConfiguration configuration) async {
    final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
      'startSession',
      configuration.toMap(),
    );
    return AppSnapshot.fromMap(result ?? <dynamic, dynamic>{});
  }

  Future<AppSnapshot> stopSession() async {
    final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
      'stopSession',
    );
    return AppSnapshot.fromMap(result ?? <dynamic, dynamic>{});
  }

  Future<AppSnapshot> swapRole(SessionRole role) async {
    final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
      'swapRole',
      {'role': role.key},
    );
    return AppSnapshot.fromMap(result ?? <dynamic, dynamic>{});
  }

  Future<AppSnapshot> setAudioRoute(AudioRoute route) async {
    final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
      'setAudioRoute',
      {'audioRoute': route.key},
    );
    return AppSnapshot.fromMap(result ?? <dynamic, dynamic>{});
  }

  Future<AppSnapshot> getSnapshot() async {
    final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
      'getSnapshot',
    );
    return AppSnapshot.fromMap(result ?? <dynamic, dynamic>{});
  }

  Future<List<String>> getAvailableRoutes() async {
    final result = await _methodChannel.invokeListMethod<dynamic>(
      'getAvailableRoutes',
    );
    return result?.map((item) => '$item').toList() ?? const [];
  }

  Future<List<AudioOutputDevice>> getRouteDevices() async {
    final result = await _methodChannel.invokeListMethod<dynamic>(
      'getRouteDevices',
    );
    return result
            ?.whereType<Map<dynamic, dynamic>>()
            .map(AudioOutputDevice.fromMap)
            .toList() ??
        const [];
  }

  Future<List<BluetoothDevice>> getBluetoothDevices() async {
    final result = await _methodChannel.invokeListMethod<dynamic>(
      'getBluetoothDevices',
    );
    return result
            ?.whereType<Map<dynamic, dynamic>>()
            .map(BluetoothDevice.fromMap)
            .toList() ??
        const [];
  }

  Future<void> openBluetoothSettings() async {
    await _methodChannel.invokeMethod<void>('openBluetoothSettings');
  }

  Future<AppSnapshot> setHearingEnhancement(
    Map<String, dynamic> payload,
  ) async {
    final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
      'setHearingEnhancement',
      payload,
    );
    return AppSnapshot.fromMap(result ?? <dynamic, dynamic>{});
  }

  Stream<AppSnapshot> watchSnapshots() {
    return _snapshotStream ??= _eventChannel
        .receiveBroadcastStream()
        .map((event) => AppSnapshot.fromMap(event as Map<dynamic, dynamic>))
        .asBroadcastStream();
  }
}
