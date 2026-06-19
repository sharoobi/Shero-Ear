class PermissionSnapshot {
  const PermissionSnapshot({
    required this.microphoneGranted,
    required this.bluetoothConnectGranted,
    required this.bluetoothScanGranted,
    required this.notificationsGranted,
    required this.nearbyWifiGranted,
    required this.locationGranted,
  });

  final bool microphoneGranted;
  final bool bluetoothConnectGranted;
  final bool bluetoothScanGranted;
  final bool notificationsGranted;
  final bool nearbyWifiGranted;
  final bool locationGranted;

  bool get allRequiredGranted =>
      microphoneGranted &&
      (bluetoothConnectGranted ||
          locationGranted) && // Fallback for BT connect on old Android
      (bluetoothScanGranted || locationGranted) && // Fallback for BT scan
      notificationsGranted &&
      (nearbyWifiGranted || locationGranted); // Fallback for nearby Wi-Fi

  factory PermissionSnapshot.initial() {
    return const PermissionSnapshot(
      microphoneGranted: false,
      bluetoothConnectGranted: false,
      bluetoothScanGranted: false,
      notificationsGranted: false,
      nearbyWifiGranted: false,
      locationGranted: false,
    );
  }
}
