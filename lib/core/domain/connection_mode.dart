enum ConnectionMode {
  localWifi(
    key: 'local_wifi',
    title: 'Local Wi-Fi',
    subtitle: 'For halls, classrooms, and same-network low-latency listening.',
  ),
  wifiDirect(
    key: 'wifi_direct',
    title: 'Wi-Fi Direct',
    subtitle: 'For nearby devices without depending on a shared router.',
  ),
  remoteRelay(
    key: 'remote_relay',
    title: 'Remote Relay',
    subtitle: 'For listening across the internet with TURN fallback.',
  ),
  bluetoothAssist(
    key: 'bluetooth_assist',
    title: 'Bluetooth Assist',
    subtitle:
        'Use Bluetooth as an endpoint assist mode, not the main phone-to-phone transport.',
  ),
  bluetoothDirectExperimental(
    key: 'bluetooth_direct_experimental',
    title: 'Bluetooth Direct (Experimental)',
    subtitle:
        'Expose an experimental phone-to-phone Bluetooth path and fall back to WebRTC when needed.',
  );

  const ConnectionMode({
    required this.key,
    required this.title,
    required this.subtitle,
  });

  final String key;
  final String title;
  final String subtitle;
}

ConnectionMode connectionModeFromKey(String key) {
  return ConnectionMode.values.firstWhere(
    (value) => value.key == key,
    orElse: () => ConnectionMode.localWifi,
  );
}
