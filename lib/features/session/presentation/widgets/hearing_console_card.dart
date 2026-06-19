import 'package:flutter/material.dart';
import 'package:sharoobi/l10n/app_localizations.dart';

import '../../../../core/domain/hearing_enhancement_settings.dart';
import '../../application/session_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/common_widgets.dart';

class HearingConsoleCard extends StatelessWidget {
  const HearingConsoleCard({super.key, required this.controller});

  final SessionController controller;

  static const _profiles = <String, String>{
    'flat': 'Flat',
    'speech_boost': 'Speech',
    'presence': 'Presence',
    'warm': 'Warm',
    'custom': 'Custom',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final enhancement = controller.configuration.hearingEnhancement;

    return SectionCard(
      title: l10n.hearingConsoleTitle,
      subtitle: l10n.hearingConsoleDesc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Master Gain
          _HeaderRow(
            title: l10n.masterGainLabel,
            value: '${enhancement.masterGainDb.toStringAsFixed(0)} dB',
          ),
          const SizedBox(height: AppDesignTokens.space8),
          Slider(
            min: -15,
            max: 15,
            divisions: 30,
            value: enhancement.masterGainDb,
            onChanged: controller.busy ? null : controller.setMasterGain,
          ),
          const SizedBox(height: AppDesignTokens.space16),

          // Voice Focus
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.voiceFocusLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.space2),
                    Text(
                      l10n.voiceFocusDesc,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDesignTokens.space12),
              Switch(
                value: enhancement.voiceFocusEnabled,
                onChanged: controller.busy ? null : controller.setVoiceFocus,
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.space16),

          // Quick Presets
          _HeaderRow(
            title: l10n.quickPresetLabel,
            value: _profiles[enhancement.quickProfileKey] ?? 'Custom',
          ),
          const SizedBox(height: AppDesignTokens.space8),
          Wrap(
            spacing: AppDesignTokens.space8,
            runSpacing: AppDesignTokens.space8,
            children: _profiles.entries.map((entry) {
              final selected = enhancement.quickProfileKey == entry.key;
              return ChoiceChip(
                selected: selected,
                label: Text(entry.value),
                onSelected: controller.busy
                    ? null
                    : (_) {
                        controller.setQuickProfile(entry.key);
                      },
              );
            }).toList(),
          ),
          const SizedBox(height: AppDesignTokens.space16),

          // Equalizer
          Text(
            l10n.equalizerLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space12),
          SizedBox(
            height: 220,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(enhancement.eqBandGains.length, (index) {
                return Expanded(
                  child: _EqBand(
                    label: HearingEnhancementSettings.bandLabels[index],
                    value: enhancement.eqBandGains[index],
                    onChanged: controller.busy
                        ? null
                        : (value) {
                            controller.setEqBand(index, value);
                          },
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _EqBand extends StatelessWidget {
  const _EqBand({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          '${value.toStringAsFixed(0)} dB',
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDesignTokens.space4),
        Expanded(
          child: RotatedBox(
            quarterTurns: 3,
            child: Slider(
              min: -15,
              max: 15,
              divisions: 30,
              value: value,
              onChanged: onChanged,
            ),
          ),
        ),
        const SizedBox(height: AppDesignTokens.space2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
