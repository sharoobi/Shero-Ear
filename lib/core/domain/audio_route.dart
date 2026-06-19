enum AudioRoute {
  bluetoothHeadset(
    key: 'bluetooth_headset',
    title: 'Bluetooth headset',
    subtitle:
        'Receiver audio goes to the paired Bluetooth communication device.',
  ),
  wiredHeadset(
    key: 'wired_headset',
    title: 'Wired headset',
    subtitle: 'Use the wired output path when available.',
  ),
  phoneEarpiece(
    key: 'phone_earpiece',
    title: 'Phone earpiece',
    subtitle: 'Private playback through the device earpiece.',
  ),
  phoneSpeaker(
    key: 'phone_speaker',
    title: 'Phone speaker',
    subtitle: 'Fallback monitoring through the built-in speaker.',
  );

  const AudioRoute({
    required this.key,
    required this.title,
    required this.subtitle,
  });

  final String key;
  final String title;
  final String subtitle;
}

AudioRoute audioRouteFromKey(String key) {
  return AudioRoute.values.firstWhere(
    (value) => value.key == key,
    orElse: () => AudioRoute.phoneSpeaker,
  );
}
