class HearingEnhancementSettings {
  const HearingEnhancementSettings({
    required this.masterGainDb,
    required this.voiceFocusEnabled,
    required this.quickProfileKey,
    required this.eqBandGains,
  });

  final double masterGainDb;
  final bool voiceFocusEnabled;
  final String quickProfileKey;
  final List<double> eqBandGains;

  static const bandLabels = <String>[
    '60 Hz',
    '230 Hz',
    '910 Hz',
    '3.6 kHz',
    '14 kHz',
  ];

  factory HearingEnhancementSettings.initial() {
    return const HearingEnhancementSettings(
      masterGainDb: 0,
      voiceFocusEnabled: true,
      quickProfileKey: 'speech_boost',
      eqBandGains: [0, 2, 4, 3, 1],
    );
  }

  HearingEnhancementSettings copyWith({
    double? masterGainDb,
    bool? voiceFocusEnabled,
    String? quickProfileKey,
    List<double>? eqBandGains,
  }) {
    return HearingEnhancementSettings(
      masterGainDb: masterGainDb ?? this.masterGainDb,
      voiceFocusEnabled: voiceFocusEnabled ?? this.voiceFocusEnabled,
      quickProfileKey: quickProfileKey ?? this.quickProfileKey,
      eqBandGains: eqBandGains ?? this.eqBandGains,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'masterGainDb': masterGainDb,
      'voiceFocusEnabled': voiceFocusEnabled,
      'quickProfileKey': quickProfileKey,
      'eqBandGains': eqBandGains,
    };
  }
}
