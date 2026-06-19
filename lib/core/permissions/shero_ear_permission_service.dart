import 'dart:io';

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import 'permission_snapshot.dart';

class SheroEarPermissionService {
  static const MethodChannel _platformChannel = MethodChannel(
    'shero_ear/platform',
  );

  Future<PermissionSnapshot> getSnapshot() async {
    final sdkInt = await _getAndroidSdkInt();
    final microphone = await Permission.microphone.status;
    final bluetoothConnect = sdkInt >= 31
        ? await Permission.bluetoothConnect.status
        : PermissionStatus.granted;
    final bluetoothScan = sdkInt >= 31
        ? await Permission.bluetoothScan.status
        : PermissionStatus.granted;
    final notifications = sdkInt >= 33
        ? await Permission.notification.status
        : PermissionStatus.granted;
    final nearbyWifi = sdkInt >= 33
        ? await Permission.nearbyWifiDevices.status
        : PermissionStatus.granted;
    final location = await Permission.locationWhenInUse.status;

    return PermissionSnapshot(
      microphoneGranted: microphone.isGranted,
      bluetoothConnectGranted: bluetoothConnect.isGranted,
      bluetoothScanGranted: bluetoothScan.isGranted,
      notificationsGranted: notifications.isGranted,
      nearbyWifiGranted: nearbyWifi.isGranted,
      locationGranted: location.isGranted,
    );
  }

  Future<PermissionSnapshot> requestAll() async {
    final sdkInt = await _getAndroidSdkInt();
    final permissions = <Permission>[
      Permission.microphone,
      Permission.locationWhenInUse,
    ];

    if (sdkInt >= 31) {
      permissions.addAll([
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
      ]);
    }
    if (sdkInt >= 33) {
      permissions.addAll([
        Permission.notification,
        Permission.nearbyWifiDevices,
      ]);
    }

    await permissions.request();

    return getSnapshot();
  }

  Future<int> _getAndroidSdkInt() async {
    if (!Platform.isAndroid) {
      return 999;
    }

    final value = await _platformChannel.invokeMethod<int>('getAndroidSdkInt');
    return value ?? 999;
  }
}
