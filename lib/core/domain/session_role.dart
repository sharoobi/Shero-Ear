enum SessionRole {
  sender(
    key: 'sender',
    title: 'Sender',
    subtitle: 'Capture and transmit live voice from this device.',
  ),
  receiver(
    key: 'receiver',
    title: 'Receiver',
    subtitle: 'Listen from this device through the selected output route.',
  ),
  duplex(
    key: 'duplex',
    title: 'Two-way',
    subtitle: 'Bidirectional mode for later intercom-grade expansion.',
  );

  const SessionRole({
    required this.key,
    required this.title,
    required this.subtitle,
  });

  final String key;
  final String title;
  final String subtitle;
}

SessionRole sessionRoleFromKey(String key) {
  return SessionRole.values.firstWhere(
    (value) => value.key == key,
    orElse: () => SessionRole.receiver,
  );
}
