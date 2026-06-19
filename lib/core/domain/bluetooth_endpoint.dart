class BluetoothEndpoint {
  const BluetoothEndpoint({
    required this.id,
    required this.name,
    required this.address,
    required this.category,
    required this.suggestedRouteKey,
  });

  final String id;
  final String name;
  final String address;
  final String category;
  final String suggestedRouteKey;

  factory BluetoothEndpoint.fromMap(Map<dynamic, dynamic> map) {
    return BluetoothEndpoint(
      id: '${map['id'] ?? 'unknown'}',
      name: '${map['name'] ?? 'Unknown Bluetooth device'}',
      address: '${map['address'] ?? '--'}',
      category: '${map['category'] ?? 'Bluetooth'}',
      suggestedRouteKey: '${map['suggestedRouteKey'] ?? 'bluetooth_headset'}',
    );
  }
}
