import 'package:flutter/material.dart';
import 'package:sharoobi/l10n/app_localizations.dart';
import '../../../../core/domain/audio_route.dart';
import '../../../../core/domain/connection_mode.dart';
import '../../application/session_controller.dart';
import '../../../settings/application/settings_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/common_widgets.dart';

class HomeDashboardView extends StatelessWidget {
  const HomeDashboardView({
    super.key,
    required this.controller,
    required this.settingsController,
  });

  final SessionController controller;
  final SettingsController settingsController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = theme.colorScheme;
    final permissionsReady = controller.permissions.allRequiredGranted;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.bgGradientTop, AppColors.bgGradientBottom],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppDesignTokens.space20),
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Shero Ear',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: colorScheme.onSurface,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: settingsController.toggleLanguage,
                    icon: const Icon(Icons.language_rounded),
                    tooltip: l10n.languageLabel,
                    style: IconButton.styleFrom(
                      minimumSize: const Size.fromRadius(
                        AppDesignTokens.touchTargetMin / 2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDesignTokens.space10),
              Text(
                'Assistive listening, remote microphone relay, and Bluetooth hearing control in one structured workflow.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                  height: AppDesignTokens.lineHeightRelaxed,
                ),
              ),
              const SizedBox(height: AppDesignTokens.space24),

              // Hero Panel - Quick Status
              _HeroPanel(
                permissionsReady: permissionsReady,
                routesCount: controller.availableRoutes.length,
                draftCode:
                    controller.handshakeBundle?.pairingCode ?? l10n.draftLabel,
              ),
              const SizedBox(height: AppDesignTokens.space24),

              // Section Title
              Text(
                'Quick Start',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppDesignTokens.space16),

              // Feature Tiles Grid (2 columns)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: AppDesignTokens.space12,
                mainAxisSpacing: AppDesignTokens.space12,
                childAspectRatio: 1.1,
                children: [
                  _FeatureTile(
                    icon: Icons.wifi_tethering_rounded,
                    title: l10n.hostSessionLabel,
                    subtitle:
                        'Start a microphone source and publish a joinable session.',
                    accent: AppColors.primary,
                    onTap: controller.beginHosting,
                  ),
                  _FeatureTile(
                    icon: Icons.login_rounded,
                    title: l10n.joinSessionLabel,
                    subtitle:
                        'Join with code, relay, local host, or staged Bluetooth flow.',
                    accent: AppColors.secondary,
                    onTap: controller.beginJoining,
                  ),
                  _FeatureTile(
                    icon: Icons.bluetooth_audio_rounded,
                    title: l10n.bluetoothOutputLabel,
                    subtitle:
                        'Prepare receiver mode with Bluetooth route and headset-first output.',
                    accent: const Color(0xFF57CC99),
                    onTap: () {
                      controller.beginJoining();
                      controller.updateConnectionMode(
                        ConnectionMode.bluetoothAssist,
                      );
                      controller.updateAudioRoute(
                        controller.availableRoutes.contains(
                              AudioRoute.bluetoothHeadset,
                            )
                            ? AudioRoute.bluetoothHeadset
                            : AudioRoute.phoneSpeaker,
                      );
                    },
                  ),
                  _FeatureTile(
                    icon: Icons.qr_code_scanner_rounded,
                    title: 'Remote Relay',
                    subtitle:
                        'Join or host across the internet using a session id and relay bridge.',
                    accent: const Color(0xFFFF9F1C),
                    onTap: () {
                      controller.beginJoining();
                      controller.updateConnectionMode(
                        ConnectionMode.remoteRelay,
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppDesignTokens.space24),

              // Control Surfaces Section Title
              Text(
                'Control Surfaces',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppDesignTokens.space16),

              // Wide Surface Cards
              _WideSurfaceCard(
                icon: Icons.usb_rounded,
                title: 'Device Hub',
                description:
                    'Inspect Bluetooth pairings, wired outputs, and permission readiness before starting a session.',
                accent: const Color(0xFF4CC9F0),
                onTap: controller.openDeviceHub,
              ),
              const SizedBox(height: AppDesignTokens.space12),
              _WideSurfaceCard(
                icon: Icons.tune_rounded,
                title: 'Audio Lab',
                description:
                    'Tune voice focus, gain, presets, and output routing without burying controls inside connection forms.',
                accent: AppColors.primary,
                onTap: controller.openAudioLab,
              ),
              const SizedBox(height: AppDesignTokens.space24),

              // System Status Strip
              _SystemStrip(
                permissionsReady: permissionsReady,
                bluetoothReady:
                    controller.permissions.bluetoothConnectGranted ||
                    controller.permissions.bluetoothScanGranted,
                routeLabel: controller.configuration.audioRoute.title,
                onReviewPermissions: controller.requestPermissions,
              ),
              const SizedBox(height: AppDesignTokens.space32),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.permissionsReady,
    required this.routesCount,
    required this.draftCode,
  });

  final bool permissionsReady;
  final int routesCount;
  final String draftCode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppDesignTokens.space22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusXXLarge),
        gradient: const LinearGradient(
          colors: [Color(0xFFEF233C), Color(0xFF8D1C26)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGlow,
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppDesignTokens.space10,
            runSpacing: AppDesignTokens.space10,
            children: [
              _Pill(
                label: permissionsReady
                    ? 'System Ready'
                    : 'Permissions Pending',
                icon: permissionsReady
                    ? Icons.check_circle_rounded
                    : Icons.pending_rounded,
                color: permissionsReady ? AppColors.success : AppColors.warning,
              ),
              _Pill(
                label: 'Routes $routesCount',
                icon: Icons.route_rounded,
                color: AppColors.secondary,
              ),
              _Pill(
                label: draftCode,
                icon: Icons.qr_code_rounded,
                color: colorScheme.onSecondary,
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.space18),
          Text(
            'Choose a clean path: host, join, or prepare a direct Bluetooth listening target.',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: Colors.white,
              height: AppDesignTokens.lineHeightRelaxed,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space18),
          Wrap(
            spacing: AppDesignTokens.space10,
            runSpacing: AppDesignTokens.space10,
            children: [
              FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF7D1421),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.space20,
                    vertical: AppDesignTokens.space14,
                  ),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Host Session'),
              ),
              FilledButton.tonal(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesignTokens.space20,
                    vertical: AppDesignTokens.space14,
                  ),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Join Session'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.icon, required this.color});

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDesignTokens.space12,
        vertical: AppDesignTokens.space8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusPill),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppDesignTokens.iconSmall, color: color),
          const SizedBox(width: AppDesignTokens.space6),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: color,
              fontSize: AppDesignTokens.fontSizeS,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: AppDesignTokens.elevationLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusXLarge),
        side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusXLarge),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppDesignTokens.space18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: AppDesignTokens.touchTargetMedium,
                height: AppDesignTokens.touchTargetMedium,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(
                    AppDesignTokens.radiusMedium,
                  ),
                ),
                child: Icon(
                  icon,
                  color: accent,
                  size: AppDesignTokens.iconLarge,
                ),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppDesignTokens.space6),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                  height: AppDesignTokens.lineHeightNormal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WideSurfaceCard extends StatelessWidget {
  const _WideSurfaceCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: AppDesignTokens.space12),
      elevation: AppDesignTokens.elevationLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusXLarge),
        side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusXLarge),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppDesignTokens.space18),
          child: Row(
            children: [
              Container(
                width: AppDesignTokens.touchTargetMedium,
                height: AppDesignTokens.touchTargetMedium,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(
                    AppDesignTokens.radiusMedium,
                  ),
                ),
                child: Icon(
                  icon,
                  color: accent,
                  size: AppDesignTokens.iconLarge,
                ),
              ),
              const SizedBox(width: AppDesignTokens.space16),
               Expanded(
                 child: Column(
                   mainAxisSize: MainAxisSize.min,
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppDesignTokens.space6),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textMuted,
                        height: AppDesignTokens.lineHeightNormal,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: AppDesignTokens.iconSmall,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SystemStrip extends StatelessWidget {
  const _SystemStrip({
    required this.permissionsReady,
    required this.bluetoothReady,
    required this.routeLabel,
    required this.onReviewPermissions,
  });

  final bool permissionsReady;
  final bool bluetoothReady;
  final String routeLabel;
  final VoidCallback onReviewPermissions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SectionCard(
      margin: EdgeInsets.zero,
      title: 'Runtime Snapshot',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppDesignTokens.space10,
            runSpacing: AppDesignTokens.space10,
            children: [
              _Pill(
                label: permissionsReady
                    ? 'Permissions Ready'
                    : 'Permissions Needed',
                icon: permissionsReady
                    ? Icons.check_circle_rounded
                    : Icons.error_rounded,
                color: permissionsReady ? AppColors.success : AppColors.error,
              ),
              _Pill(
                label: bluetoothReady ? 'Bluetooth Ready' : 'Bluetooth Pending',
                icon: bluetoothReady
                    ? Icons.bluetooth_connected_rounded
                    : Icons.bluetooth_rounded,
                color: bluetoothReady ? AppColors.success : AppColors.warning,
              ),
              _Pill(
                label: routeLabel,
                icon: Icons.audio_file_rounded,
                color: colorScheme.secondary,
              ),
            ],
          ),
          const SizedBox(height: AppDesignTokens.space14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: onReviewPermissions,
              icon: const Icon(Icons.security_rounded),
              label: const Text('Review Permissions'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDesignTokens.space14,
                ),
                textStyle: theme.textTheme.labelLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
