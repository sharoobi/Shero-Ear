class BluetoothDevice {
  const BluetoothDevice({
    required this.id,
    required this.name,
    required this.address,
    required this.typeLabel,
    required this.isConnected,
    required this.supportsAudio,
  });

  final String id;
  final String name;
  final String address;
  final String typeLabel;
  final bool isConnected;
  final bool supportsAudio;

  factory BluetoothDevice.fromMap(Map<dynamic, dynamic> map) {
    return BluetoothDevice(
      id: '${map['id'] ?? 'unknown'}',
      name: '${map['name'] ?? 'Unknown Bluetooth device'}',
      address: '${map['address'] ?? ''}',
      typeLabel: '${map['typeLabel'] ?? 'Bluetooth'}',
      isConnected: map['isConnected'] == true,
      supportsAudio: map['supportsAudio'] != false,
    );
  }
}
