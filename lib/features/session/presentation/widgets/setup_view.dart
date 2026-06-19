import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sharoobi/l10n/app_localizations.dart';

import '../../../../core/domain/audio_route.dart';
import '../../../../core/domain/connection_mode.dart';
import '../../../../core/domain/latency_profile.dart';
import '../../../../core/domain/session_role.dart';
import '../../application/session_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/common_widgets.dart';
import 'hearing_console_card.dart';

class SetupView extends StatelessWidget {
  const SetupView({super.key, required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final configuration = controller.configuration;
    final draft = controller.handshakeBundle;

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
                  _IconButton(
                    icon: Icons.arrow_back_rounded,
                    onPressed: controller.goHome,
                  ),
                  const SizedBox(width: AppDesignTokens.space8),
                  Expanded(
                    child: Text(
                      l10n.setupHostTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDesignTokens.space16),

              // Pairing Draft Card (if not Bluetooth/WiFi Direct)
              if (!controller.usesBluetoothMode &&
                  !controller.usesWifiDirect) ...[
                _PairingDraftCard(
                  code: draft?.pairingCode ?? '------',
                  onCopy: draft == null
                      ? null
                      : () {
                          Clipboard.setData(
                            ClipboardData(text: draft.pairingCode),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.pairCodeCopied),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                ),
                const SizedBox(height: AppDesignTokens.space16),
              ],

              // Session Name
              TextFormField(
                initialValue: configuration.sessionName,
                onChanged: controller.updateSessionName,
                decoration: InputDecoration(
                  labelText: l10n.sessionNameLabel,
                  hintText: l10n.sessionNameHint,
                ),
              ),
              const SizedBox(height: AppDesignTokens.space16),

              // Connection Mode
              _OptionGroup<ConnectionMode>(
                title: l10n.connectionModeLabel,
                helper: 'Direct and local options are usually fastest.',
                options: ConnectionMode.values,
                currentValue: configuration.connectionMode,
                onSelected: controller.updateConnectionMode,
                itemTitle: (value) => value.title,
                itemSubtitle: (value) => value.subtitle,
              ),
              const SizedBox(height: AppDesignTokens.space16),

              // Remote Relay Config
              if (controller.usesRemoteRelay) ...[
                SectionCard(
                  title: l10n.remoteRelayLabel,
                  child: Column(
                    children: [
                      TextFormField(
                        initialValue: controller.remoteBridgeUrl,
                        onChanged: controller.updateRemoteBridgeUrl,
                        decoration: InputDecoration(
                          labelText: l10n.relayServerUrl,
                          hintText: 'ws://192.168.1.12:8080/ws',
                        ),
                      ),
                      const SizedBox(height: AppDesignTokens.space16),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.remoteSessionId),
                        subtitle: Text(draft?.sessionId ?? '---'),
                        trailing: IconButton(
                          onPressed: draft == null
                              ? null
                              : () {
                                  Clipboard.setData(
                                    ClipboardData(text: draft.sessionId),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.remoteSessionCopied),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.copy_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDesignTokens.space16),
              ],

              // Bluetooth specific
              if (controller.usesBluetoothMode) ...[
                _BluetoothModeCard(controller: controller),
                const SizedBox(height: AppDesignTokens.space16),
              ],

              // WiFi Direct specific
              if (controller.usesWifiDirect) ...[
                const _WifiDirectModeCard(),
                const SizedBox(height: AppDesignTokens.space16),
              ],

              // Permissions Section
              SectionCard(
                title: l10n.permissionsSectionTitle,
                child: Column(
                  children: [
                    _PermissionRow(
                      title: l10n.permissionMicrophone,
                      granted: controller.permissions.microphoneGranted,
                    ),
                    _PermissionRow(
                      title: l10n.permissionBluetooth,
                      granted:
                          controller.permissions.bluetoothConnectGranted ||
                          controller.permissions.bluetoothScanGranted,
                    ),
                    _PermissionRow(
                      title: l10n.permissionLocalDiscovery,
                      granted:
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

              // Role
              _OptionGroup<SessionRole>(
                title: l10n.roleLabel,
                options: SessionRole.values,
                currentValue: configuration.role,
                onSelected: controller.updateRole,
                itemTitle: (value) => switch (value) {
                  SessionRole.sender => l10n.roleSender,
                  SessionRole.receiver => l10n.roleReceiver,
                  SessionRole.duplex => l10n.roleDuplex,
                },
                itemSubtitle: (value) => switch (value) {
                  SessionRole.sender => l10n.roleSenderDesc,
                  SessionRole.receiver => l10n.roleReceiverDesc,
                  SessionRole.duplex => l10n.roleDuplexDesc,
                },
              ),
              const SizedBox(height: AppDesignTokens.space16),

              // Audio Route
              _OptionGroup<AudioRoute>(
                title: l10n.audioRouteLabel,
                helper:
                    'Choose the playback route that fits your monitoring setup.',
                options: controller.availableRoutes,
                currentValue: configuration.audioRoute,
                onSelected: controller.updateAudioRoute,
                itemTitle: (value) => value.title,
                itemSubtitle: (value) => value.subtitle,
              ),
              const SizedBox(height: AppDesignTokens.space16),

              // Detected Outputs
              _DetectedOutputsCard(controller: controller),
              const SizedBox(height: AppDesignTokens.space16),

              // Hearing Console
              HearingConsoleCard(controller: controller),
              const SizedBox(height: AppDesignTokens.space16),

              // Latency Profile
              _OptionGroup<LatencyProfile>(
                title: l10n.latencyProfileLabel,
                helper:
                    'Lower latency feels faster. More resilient profiles behave better on weaker connections.',
                options: LatencyProfile.values,
                currentValue: configuration.latencyProfile,
                onSelected: controller.updateLatencyProfile,
                itemTitle: (value) => value.title,
                itemSubtitle: (value) => value.subtitle,
              ),
              const SizedBox(height: AppDesignTokens.space16),

              // Runtime Options
              SectionCard(
                title: l10n.runtimeOptions,
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: configuration.enableNoiseReduction,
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
                      value: configuration.enableDiagnosticsOverlay,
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
              const SizedBox(height: AppDesignTokens.space16),

              // Error Banner
              if (controller.errorMessage case final message?) ...[
                InfoBanner(message: message, type: InfoBannerType.error),
                const SizedBox(height: AppDesignTokens.space16),
              ],

              // Start Button
              FilledButton.icon(
                onPressed: controller.busy
                    ? null
                    : () {
                        if (!controller.ensurePermissionsReadyForUi(l10n))
                          return;
                        controller.startHostSession();
                      },
                icon: controller.busy
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(_startIcon(controller)),
                label: Text(l10n.startBtn),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDesignTokens.space16,
                  ),
                  textStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: AppDesignTokens.space48),
            ],
          ),
        ),
      ),
    );
  }

  IconData _startIcon(SessionController controller) {
    if (controller.usesBluetoothMode) return Icons.bluetooth_audio_rounded;
    if (controller.usesWifiDirect) return Icons.wifi_find_rounded;
    return Icons.wifi_tethering_rounded;
  }
}

// MARK: - Sub-widgets

class _PairingDraftCard extends StatelessWidget {
  const _PairingDraftCard({required this.code, required this.onCopy});
  final String code;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Card(
      elevation: AppDesignTokens.elevationLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusXLarge),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDesignTokens.radiusXLarge),
        onTap: onCopy,
        child: Padding(
          padding: const EdgeInsets.all(AppDesignTokens.space18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.localPairingDraft,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppDesignTokens.space12),
              Text(
                code,
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppDesignTokens.space8),
              Text(
                l10n.shareCodeInstruct,
                style: theme.textTheme.bodyMedium?.copyWith(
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

class _DetectedOutputsCard extends StatelessWidget {
  const _DetectedOutputsCard({required this.controller});
  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SectionCard(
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
                padding: const EdgeInsets.only(bottom: AppDesignTokens.space10),
                child: Row(
                  children: [
                    Icon(
                      controller.configuration.audioRoute.key == device.routeKey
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
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${device.typeLabel} - ${device.routeKey}',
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
    );
  }
}

class _BluetoothModeCard extends StatelessWidget {
  const _BluetoothModeCard({required this.controller});
  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final title = controller.usesBluetoothAssist
        ? l10n.bluetoothAssistTitle
        : l10n.bluetoothDirectTitle;
    final description = controller.usesBluetoothAssist
        ? l10n.bluetoothAssistDesc
        : l10n.bluetoothDirectDesc;

    return SectionCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          if (controller.usesBluetoothDirect) ...[
            const SizedBox(height: AppDesignTokens.space10),
            InfoBanner(
              message: l10n.bluetoothDirectWarning,
              type: InfoBannerType.warning,
            ),
          ],
          const SizedBox(height: AppDesignTokens.space14),
          Text(
            l10n.bluetoothReadyDevicesLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDesignTokens.space10),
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
                padding: const EdgeInsets.only(bottom: AppDesignTokens.space10),
                child: SelectionTile(
                  icon: device.supportsAudio
                      ? Icons.headset_mic_rounded
                      : Icons.bluetooth_rounded,
                  title: device.name,
                  subtitle:
                      '${device.typeLabel} · ${device.address}'
                      '${device.isConnected ? ' · ${l10n.connectedLabel}' : ''}'
                      '${device.supportsAudio ? ' · ${l10n.audioCapableLabel}' : ' · ${l10n.genericDeviceLabel}'}',
                  selected: controller.selectedBluetoothDeviceId == device.id,
                  onTap: controller.busy
                      ? null
                      : () => controller.selectBluetoothDevice(device.id),
                ),
              ),
            ),
          const SizedBox(height: AppDesignTokens.space8),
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
          const SizedBox(height: AppDesignTokens.space4),
          Text(
            'Tip: choose a connected audio-capable device for the most reliable monitoring path.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _WifiDirectModeCard extends StatelessWidget {
  const _WifiDirectModeCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SectionCard(
      title: l10n.wifiDirectTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.wifiDirectDesc,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppDesignTokens.space10),
          InfoBanner(
            message: l10n.wifiDirectNoIp,
            type: InfoBannerType.warning,
          ),
        ],
      ),
    );
  }
}

class _OptionGroup<T> extends StatelessWidget {
  const _OptionGroup({
    required this.title,
    required this.options,
    required this.currentValue,
    required this.onSelected,
    required this.itemTitle,
    required this.itemSubtitle,
    this.helper,
  });

  final String title;
  final String? helper;
  final List<T> options;
  final T currentValue;
  final ValueChanged<T> onSelected;
  final String Function(T value) itemTitle;
  final String Function(T value) itemSubtitle;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      subtitle: helper,
      child: Column(
        children: [
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDesignTokens.space10),
              child: SelectionTile(
                icon:
                    Icons.circle_rounded, // Could customize with icon function
                title: itemTitle(option),
                subtitle: itemSubtitle(option),
                selected: option == currentValue,
                onTap: () => onSelected(option),
              ),
            ),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({required this.title, required this.granted});
  final String title;
  final bool granted;

  @override
  Widget build(BuildContext context) {
    final color = granted ? AppColors.success : AppColors.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDesignTokens.space10),
      child: Row(
        children: [
          Icon(
            granted ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: color,
            size: AppDesignTokens.iconMedium,
          ),
          const SizedBox(width: AppDesignTokens.space10),
          Expanded(child: Text(title)),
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
