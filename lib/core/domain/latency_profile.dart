enum LatencyProfile {
  ultraLow(
    key: 'ultra_low',
    title: 'Ultra Low',
    subtitle:
        'Aggressive buffering for near-field listening on stable networks.',
  ),
  adaptive(
    key: 'adaptive',
    title: 'Adaptive',
    subtitle:
        'Balanced mode for most halls, classrooms, and mixed device quality.',
  ),
  resilient(
    key: 'resilient',
    title: 'Resilient',
    subtitle: 'Smoother audio under weaker links and variable device routing.',
  );

  const LatencyProfile({
    required this.key,
    required this.title,
    required this.subtitle,
  });

  final String key;
  final String title;
  final String subtitle;
}

LatencyProfile latencyProfileFromKey(String key) {
  return LatencyProfile.values.firstWhere(
    (value) => value.key == key,
    orElse: () => LatencyProfile.adaptive,
  );
}
