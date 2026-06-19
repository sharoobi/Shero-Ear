import 'package:flutter/material.dart';
import 'package:sharoobi/l10n/app_localizations.dart';
import '../../application/session_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/common_widgets.dart';

class DeviceHubView extends StatelessWidget {
  const DeviceHubView({super.key, required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = theme.colorScheme;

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
              _Header(
                title: 'Device Hub',
                subtitle:
                    'Review Bluetooth endpoints, wired outputs, and permission readiness before starting any session.',
                onBack: controller.goHome,
              ),
              const SizedBox(height: AppDesignTokens.space20),

              // Permissions Section
              SectionCard(
                title: l10n.permissionsSectionTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _StatusRow(
                      title: l10n.permissionMicrophone,
                      ready: controller.permissions.microphoneGranted,
                    ),
                    _StatusRow(
                      title: l10n.permissionBluetooth,
                      ready:
                          controller.permissions.bluetoothConnectGranted ||
                          controller.permissions.bluetoothScanGranted,
                    ),
                    _StatusRow(
                      title: l10n.permissionLocalDiscovery,
                      ready:
                          controller.permissions.nearbyWifiGranted ||
                          controller.permissions.locationGranted,
                    ),
                    const SizedBox(height: AppDesignTokens.space12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton.tonalIcon(
                        onPressed: controller.busy
                            ? null
                            : controller.requestPermissions,
                        icon: const Icon(Icons.verified_user_outlined),
                        label: Text(
                          controller.permissions.allRequiredGranted
                              ? l10n.permissionsReady
                              : l10n.grantPermissions,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDesignTokens.space16),

              // Bluetooth Devices Section
              SectionCard(
                title: l10n.bluetoothReadyDevicesLabel,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (controller.bluetoothDevices.isEmpty)
                      Text(
                        l10n.bluetoothReadyDevicesEmpty,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      )
                    else
                      ...controller.bluetoothDevices.map(
                        (device) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppDesignTokens.space10,
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              device.isConnected
                                  ? Icons.bluetooth_connected_rounded
                                  : Icons.bluetooth_rounded,
                              color: device.isConnected
                                  ? AppColors.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                            title: Text(
                              device.name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${device.typeLabel} · ${device.address}',
                            ),
                            trailing: Icon(
                              device.supportsAudio
                                  ? Icons.hearing_rounded
                                  : Icons.device_unknown_rounded,
                              size: AppDesignTokens.iconSmall,
                              color: device.supportsAudio
                                  ? AppColors.success
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    Wrap(
                      spacing: AppDesignTokens.space10,
                      runSpacing: AppDesignTokens.space10,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: controller.busy
                              ? null
                              : controller.refreshBluetoothDevices,
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(l10n.bluetoothRefreshDevices),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: controller.openBluetoothSettings,
                          icon: const Icon(Icons.settings_bluetooth_rounded),
                          label: Text(l10n.bluetoothOpenSettings),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDesignTokens.space16),

              // Detected Outputs
              SectionCard(
                title: l10n.detectedOutputsLabel,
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
                                    : AppColors.disabled,
                              ),
                              const SizedBox(width: AppDesignTokens.space10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      device.name,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    Text(
                                      '${device.typeLabel} - ${device.routeKey}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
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
                      onPressed: controller.busy
                          ? null
                          : controller.refreshRoutes,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.refreshOutputsLabel),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        _IconButton(icon: Icons.arrow_back_rounded, onPressed: onBack),
        const SizedBox(width: AppDesignTokens.space8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppDesignTokens.space4),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  height: AppDesignTokens.lineHeightNormal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.title, required this.ready});
  final String title;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final color = ready ? AppColors.success : AppColors.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDesignTokens.space10),
      child: Row(
        children: [
          Icon(
            ready ? Icons.check_circle_rounded : Icons.error_rounded,
            size: AppDesignTokens.iconMedium,
            color: color,
          ),
          const SizedBox(width: AppDesignTokens.space10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({required this.icon, required this.onPressed});
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        minimumSize: const Size.fromRadius(
          AppDesignTokens.touchTargetSmall / 2,
        ),
      ),
    );
  }
}
