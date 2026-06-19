class AudioOutputDevice {
  const AudioOutputDevice({
    required this.id,
    required this.routeKey,
    required this.name,
    required this.typeLabel,
    required this.isAvailable,
  });

  final String id;
  final String routeKey;
  final String name;
  final String typeLabel;
  final bool isAvailable;

  factory AudioOutputDevice.fromMap(Map<dynamic, dynamic> map) {
    return AudioOutputDevice(
      id: '${map['id'] ?? 'unknown'}',
      routeKey: '${map['routeKey'] ?? 'phone_speaker'}',
      name: '${map['name'] ?? 'Unknown device'}',
      typeLabel: '${map['typeLabel'] ?? 'Output'}',
      isAvailable: map['isAvailable'] != false,
    );
  }
}
