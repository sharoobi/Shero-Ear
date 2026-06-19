import 'package:flutter/material.dart';
import 'package:sharoobi/l10n/app_localizations.dart';
import '../../../../core/domain/audio_route.dart';
import '../../../../core/domain/connection_mode.dart';
import '../../../../core/domain/latency_profile.dart';
import '../../../../core/domain/session_role.dart';
import '../../application/session_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/common_widgets.dart';

class JoinSessionView extends StatefulWidget {
  const JoinSessionView({super.key, required this.controller});

  final SessionController controller;

  @override
  State<JoinSessionView> createState() => _JoinSessionViewState();
}

class _JoinSessionViewState extends State<JoinSessionView>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _currentStep = 0;

  final List<_StepConfig> _steps = const [
    _StepConfig(title: 'Connection', icon: Icons.wifi_rounded),
    _StepConfig(title: 'Role', icon: Icons.person_rounded),
    _StepConfig(title: 'Audio', icon: Icons.volume_up_rounded),
    _StepConfig(title: 'Advanced', icon: Icons.tune_rounded),
    _StepConfig(title: 'Review', icon: Icons.check_circle_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    if (step < 0 || step >= _steps.length) return;
    setState(() => _currentStep = step);
    _pageController.animateToPage(
      step,
      duration: AppDesignTokens.durationMedium,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Theme(
      data: _buildTheme(theme),
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.bgGradientTop, AppColors.bgGradientBottom],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header with Back + Title
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.space16,
                    vertical: AppDesignTokens.space12,
                  ),
                  child: Row(
                    children: [
                      _IconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        onPressed: _currentStep > 0
                            ? () => _goToStep(_currentStep - 1)
                            : null,
                      ),
                      const SizedBox(width: AppDesignTokens.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.setupJoinTitle,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colorScheme.onSurface,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: AppDesignTokens.space2),
                            Text(
                              _currentStep == _steps.length - 1
                                  ? 'Review your configuration'
                                  : 'Step ${_currentStep + 1} of ${_steps.length}: ${_steps[_currentStep].title}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDesignTokens.space8),

                // Progress Indicator
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.space16,
                  ),
                  child: Row(
                    children: List.generate(_steps.length, (index) {
                      final isActive = index == _currentStep;
                      final isCompleted = index < _currentStep;
                      return Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  color: isCompleted || isActive
                                      ? colorScheme.primary
                                      : colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            if (index < _steps.length - 1)
                              const SizedBox(width: AppDesignTokens.space2),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: AppDesignTokens.space12),

                // Page Content
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) =>
                        setState(() => _currentStep = index),
                    children: [
                      _ConnectionStep(
                        controller: widget.controller,
                        onNext: () => _goToStep(1),
                      ),
                      _RoleStep(
                        controller: widget.controller,
                        onNext: () => _goToStep(2),
                        onBack: () => _goToStep(1),
                      ),
                      _AudioStep(
                        controller: widget.controller,
                        onNext: () => _goToStep(3),
                        onBack: () => _goToStep(2),
                      ),
                      _AdvancedStep(
                        controller: widget.controller,
                        onNext: () => _goToStep(4),
                        onBack: () => _goToStep(3),
                      ),
                      _ReviewStep(
                        controller: widget.controller,
                        onBack: () => _goToStep(3),
                      ),
                    ],
                  ),
                ),

                // Sticky Bottom Action (only on last step)
                if (_currentStep == _steps.length - 1)
                  _StickyBottomAction(
                    child: _StartSessionBar(
                      busy: widget.controller.busy,
                      icon: _startIcon(widget.controller),
                      title: l10n.startBtn,
                      subtitle: _buildStartSubtitle(widget.controller, l10n),
                      onPressed: widget.controller.busy
                          ? null
                          : () {
                              if (!widget.controller
                                  .ensurePermissionsReadyForUi(l10n))
                                return;
                              widget.controller.startJoinSession(l10n);
                            },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ThemeData _buildTheme(ThemeData base) {
    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      cardColor: Colors.transparent,
    );
  }

  static IconData _startIcon(SessionController controller) {
    if (controller.usesBluetoothMode) return Icons.bluetooth_connected_rounded;
    if (controller.usesWifiDirect) return Icons.wifi_find_rounded;
    return Icons.login_rounded;
  }

  static String _buildStartSubtitle(
    SessionController controller,
    AppLocalizations l10n,
  ) {
    if (controller.busy) return 'Preparing session…';
    if (controller.usesBluetoothMode)
      return 'Bluetooth pairing and audio checks will be used.';
    if (controller.usesRemoteRelay)
      return 'A relay connection will be used for internet-based joining.';
    if (controller.usesWifiDirect)
      return 'The app will attempt to connect without relying on a shared router.';
    return 'Ready to join using your selected connection settings.';
  }
}

class _StepConfig {
  final String title;
  final IconData icon;
  const _StepConfig({required this.title, required this.icon});
}

// MARK: - Step 1: Connection Mode
class _ConnectionStep extends StatelessWidget {
  const _ConnectionStep({required this.controller, required this.onNext});
  final SessionController controller;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = controller.configuration;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppDesignTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Choose Connection Mode',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space8),
          Text(
            'Select how this device will connect to the host.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space24),

          // Connection options as large selectable cards
          ...ConnectionMode.values.map(
            (mode) => Padding(
              padding: const EdgeInsets.only(bottom: AppDesignTokens.space12),
              child: SelectionTile(
                icon: _connectionIcon(mode),
                title: mode.title,
                subtitle: mode.subtitle,
                selected: config.connectionMode == mode,
                onTap: () {
                  controller.updateConnectionMode(mode);
                  // Auto-advance after short delay for better UX
                  Future.delayed(const Duration(milliseconds: 200), onNext);
                },
              ),
            ),
          ),

          // Spacer for scroll safety
          const SizedBox(height: AppDesignTokens.space64),
        ],
      ),
    );
  }

  IconData _connectionIcon(ConnectionMode value) {
    final text = '${value.title} ${value.subtitle}'.toLowerCase();
    if (text.contains('bluetooth')) return Icons.bluetooth_connected_rounded;
    if (text.contains('relay') || text.contains('remote'))
      return Icons.language_rounded;
    if (text.contains('direct')) return Icons.wifi_find_rounded;
    if (text.contains('local') || text.contains('wifi') || text.contains('lan'))
      return Icons.wifi_rounded;
    return Icons.settings_ethernet_rounded;
  }
}

// Step 2: Role
class _RoleStep extends StatelessWidget {
  const _RoleStep({
    required this.controller,
    required this.onNext,
    required this.onBack,
  });
  final SessionController controller;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final config = controller.configuration;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppDesignTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Your Role',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space8),
          Text(
            'Choose whether this device will send, receive, or both.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space24),

          ...SessionRole.values.map(
            (role) => Padding(
              padding: const EdgeInsets.only(bottom: AppDesignTokens.space12),
              child: SelectionTile(
                icon: _roleIcon(role),
                title: _roleTitle(role, l10n),
                subtitle: _roleSubtitle(role, l10n),
                selected: config.role == role,
                onTap: () {
                  controller.updateRole(role);
                  Future.delayed(const Duration(milliseconds: 200), onNext);
                },
              ),
            ),
          ),

          const SizedBox(height: AppDesignTokens.space64),
        ],
      ),
    );
  }

  IconData _roleIcon(SessionRole role) {
    switch (role) {
      case SessionRole.sender:
        return Icons.upload_rounded;
      case SessionRole.receiver:
        return Icons.hearing_rounded;
      case SessionRole.duplex:
        return Icons.swap_calls_rounded;
    }
  }

  String _roleTitle(SessionRole role, AppLocalizations l10n) {
    return switch (role) {
      SessionRole.sender => l10n.roleSender,
      SessionRole.receiver => l10n.roleReceiver,
      SessionRole.duplex => l10n.roleDuplex,
    };
  }

  String _roleSubtitle(SessionRole role, AppLocalizations l10n) {
    return switch (role) {
      SessionRole.sender => l10n.roleSenderDesc,
      SessionRole.receiver => l10n.roleReceiverDesc,
      SessionRole.duplex => l10n.roleDuplexDesc,
    };
  }
}

// Step 3: Audio Route
class _AudioStep extends StatelessWidget {
  const _AudioStep({
    required this.controller,
    required this.onNext,
    required this.onBack,
  });
  final SessionController controller;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final config = controller.configuration;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppDesignTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Audio Output',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space8),
          Text(
            'Choose where you want to hear audio.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space24),

          SectionCard(
            title: 'Available Routes',
            subtitle: 'Select your preferred playback device.',
            child: Column(
              children: controller.availableRoutes
                  .map(
                    (route) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppDesignTokens.space10,
                      ),
                      child: SelectionTile(
                        icon: _routeIcon(route),
                        title: route.title,
                        subtitle: route.subtitle,
                        selected: config.audioRoute == route,
                        onTap: () {
                          controller.updateAudioRoute(route);
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          const SizedBox(height: AppDesignTokens.space16),

          // Detected outputs
          SectionCard(
            title: l10n.detectedOutputsLabel,
            subtitle: 'Available playback targets on this device.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (controller.outputDevices.isEmpty)
                  Text(
                    l10n.detectedOutputsEmpty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  )
                else
                  ...controller.outputDevices.map(
                    (device) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppDesignTokens.space10,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            controller.configuration.audioRoute.key ==
                                    device.routeKey
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: AppDesignTokens.iconMedium,
                            color:
                                controller.configuration.audioRoute.key ==
                                    device.routeKey
                                ? AppColors.primary
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: AppDesignTokens.space10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  device.name,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${device.typeLabel} · ${device.routeKey}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppDesignTokens.space12),
                FilledButton.tonalIcon(
                  onPressed: controller.busy ? null : controller.refreshRoutes,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.refreshOutputsLabel),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDesignTokens.space64),
        ],
      ),
    );
  }

  IconData _routeIcon(AudioRoute route) {
    final name = route.title.toLowerCase();
    if (name.contains('speaker')) return Icons.volume_up_rounded;
    if (name.contains('ear') || name.contains('earpiece'))
      return Icons.phone_in_talk_rounded;
    if (name.contains('bluetooth')) return Icons.headset_rounded;
    if (name.contains('wired') ||
        name.contains('headphone') ||
        name.contains('headset'))
      return Icons.headphones_rounded;
    return Icons.audio_file_rounded;
  }
}

// Step 4: Advanced Settings
class _AdvancedStep extends StatelessWidget {
  const _AdvancedStep({
    required this.controller,
    required this.onNext,
    required this.onBack,
  });
  final SessionController controller;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppDesignTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Advanced Settings',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space8),
          Text(
            'Fine-tune only when you need extra control.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space24),

          // Hearing Console (collapsible)
          SectionCard(
            title: l10n.hearingConsoleTitle,
            subtitle: l10n.hearingConsoleDesc,
            child: _HearingConsoleCompact(controller: controller),
          ),

          const SizedBox(height: AppDesignTokens.space16),

          // Latency Profile
          SectionCard(
            title: l10n.latencyProfileLabel,
            subtitle:
                'Lower latency feels faster but needs stronger connection.',
            child: Column(
              children: LatencyProfile.values
                  .map(
                    (profile) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppDesignTokens.space10,
                      ),
                      child: SelectionTile(
                        icon: _latencyIcon(profile),
                        title: profile.title,
                        subtitle: profile.subtitle,
                        selected:
                            controller.configuration.latencyProfile == profile,
                        onTap: () => controller.updateLatencyProfile(profile),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          const SizedBox(height: AppDesignTokens.space16),

          // Toggles
          SectionCard(
            title: l10n.runtimeOptions,
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: controller.configuration.enableNoiseReduction,
                  onChanged: controller.toggleNoiseReduction,
                  title: Text(
                    l10n.noiseReduction,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(l10n.noiseReductionDesc),
                ),
                const Divider(height: AppDesignTokens.space24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: controller.configuration.enableDiagnosticsOverlay,
                  onChanged: controller.toggleDiagnosticsOverlay,
                  title: Text(
                    l10n.diagnostics,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(l10n.diagnosticsDesc),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppDesignTokens.space64),
        ],
      ),
    );
  }

  IconData _latencyIcon(LatencyProfile value) {
    final text = value.title.toLowerCase();
    if (text.contains('ultra') || text.contains('low'))
      return Icons.flash_on_rounded;
    if (text.contains('adaptive') || text.contains('balanced'))
      return Icons.auto_graph_rounded;
    if (text.contains('resilient') || text.contains('stable'))
      return Icons.shield_rounded;
    return Icons.timer_rounded;
  }
}

// Simplified Hearing Console inside Advanced step (collapsed inside SectionCard)
class _HearingConsoleCompact extends StatelessWidget {
  const _HearingConsoleCompact({required this.controller});
  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final enhancement = controller.configuration.hearingEnhancement;

    return Column(
      children: [
        // Master gain
        _HeaderRow(
          title: l10n.masterGainLabel,
          value: '${enhancement.masterGainDb.toStringAsFixed(0)} dB',
        ),
        Slider(
          min: -15,
          max: 15,
          divisions: 30,
          value: enhancement.masterGainDb,
          onChanged: controller.busy ? null : controller.setMasterGain,
        ),
        const SizedBox(height: AppDesignTokens.space10),

        // Voice focus switch
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: enhancement.voiceFocusEnabled,
          onChanged: controller.busy ? null : controller.setVoiceFocus,
          title: Text(l10n.voiceFocusLabel),
          subtitle: Text(l10n.voiceFocusDesc),
        ),
        const SizedBox(height: AppDesignTokens.space8),

        // Quick preset chips
        Text(
          l10n.quickPresetLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppDesignTokens.space8),
        Wrap(
          spacing: AppDesignTokens.space8,
          runSpacing: AppDesignTokens.space8,
          children: const [
            _QuickPresetChip(presetKey: 'flat', label: 'Flat'),
            _QuickPresetChip(presetKey: 'speech_boost', label: 'Speech'),
            _QuickPresetChip(presetKey: 'presence', label: 'Presence'),
            _QuickPresetChip(presetKey: 'warm', label: 'Warm'),
            _QuickPresetChip(presetKey: 'custom', label: 'Custom'),
          ],
        ),
      ],
    );
  }
}

class _QuickPresetChip extends StatelessWidget {
  const _QuickPresetChip({required this.presetKey, required this.label});
  final String presetKey;
  final String label;
  // bool selected will come from controller
  final bool selected = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FilterChip(
      selected: selected,
      label: Text(label),
      onSelected: (_) {
        // TODO: controller.setQuickProfile(presetKey);
      },
      selectedColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
      checkmarkColor: theme.colorScheme.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusMedium),
      ),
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
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

// Step 5: Review & Start
class _ReviewStep extends StatelessWidget {
  const _ReviewStep({required this.controller, required this.onBack});
  final SessionController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = controller.configuration;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppDesignTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ready to Start',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space24),

          SectionCard(
            title: 'Connection',
            child: _ReviewRow(
              icon: Icons.wifi_rounded,
              label: 'Mode',
              value: config.connectionMode.title,
            ),
          ),

          SectionCard(
            title: 'Role & Audio',
            child: Column(
              children: [
                _ReviewRow(
                  icon: Icons.person_rounded,
                  label: 'Role',
                  value: config.role.name,
                ),
                const Divider(),
                _ReviewRow(
                  icon: Icons.volume_up_rounded,
                  label: 'Output',
                  value: config.audioRoute.title,
                ),
              ],
            ),
          ),

          SectionCard(
            title: 'Performance',
            child: _ReviewRow(
              icon: Icons.timer_rounded,
              label: 'Latency',
              value: config.latencyProfile.title,
            ),
          ),

          const SizedBox(height: AppDesignTokens.space24),
          const Text(
            'Double-check everything looks right before you begin.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: AppDesignTokens.space64),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDesignTokens.space8),
      child: Row(
        children: [
          Icon(
            icon,
            size: AppDesignTokens.iconSmall,
            color: AppColors.secondary,
          ),
          const SizedBox(width: AppDesignTokens.space12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// Sticky Bottom Action (same as in home_dashboard)
class _StickyBottomAction extends StatelessWidget {
  const _StickyBottomAction({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.all(AppDesignTokens.space16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(AppDesignTokens.radiusXLarge),
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.30),
              blurRadius: 30,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _StartSessionBar extends StatelessWidget {
  const _StartSessionBar({
    required this.busy,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final bool busy;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(AppDesignTokens.space10),
      child: Row(
        children: [
          Container(
            width: AppDesignTokens.touchTargetMedium,
            height: AppDesignTokens.touchTargetMedium,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppDesignTokens.radiusMedium),
            ),
            child: Icon(icon, color: colorScheme.primary),
          ),
          const SizedBox(width: AppDesignTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppDesignTokens.space2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDesignTokens.space12),
          SizedBox(
            width: 140,
            child: FilledButton.icon(
              onPressed: onPressed,
              icon: busy
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(icon),
              label: Text(title),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDesignTokens.space12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      tooltip: tooltip,
      style: IconButton.styleFrom(
        minimumSize: const Size.fromRadius(
          AppDesignTokens.touchTargetSmall / 2,
        ),
      ),
    );
  }
}
