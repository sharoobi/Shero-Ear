import 'package:flutter/material.dart';
import 'package:sharoobi/l10n/app_localizations.dart';
import '../../../../features/realtime/domain/realtime_session_snapshot.dart';
import '../../application/session_controller.dart';
import '../widgets/hearing_console_card.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/common_widgets.dart';

class LiveSessionView extends StatefulWidget {
  const LiveSessionView({super.key, required this.controller});

  final SessionController controller;

  @override
  State<LiveSessionView> createState() => _LiveSessionViewState();
}

class _LiveSessionViewState extends State<LiveSessionView>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.controller.snapshot;
    final realtime = widget.controller.realtimeSnapshot;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isConnected = realtime.phase == RealtimePhase.connected;
    final isActive = realtime.phase != RealtimePhase.idle;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgGradientTop, AppColors.bgGradientBottom],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppDesignTokens.space20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.liveSessionActive,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppDesignTokens.space6),
                        Text(
                          isActive
                              ? realtime.remoteDescription
                              : l10n.waitingForRemote,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: AppColors.textMuted,
                            height: AppDesignTokens.lineHeightNormal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: widget.controller.goHome,
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.surfaceContainerHighest,
                    ),
                    child: const Icon(Icons.home_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppDesignTokens.space32),

              // Animated Audio Visualizer
              Center(
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final pulse = isConnected ? _pulseController.value : 0.0;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        if (isConnected)
                          Container(
                            width: 150 + (pulse * 50),
                            height: 150 + (pulse * 50),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withValues(
                                alpha: 0.2 * (1 - pulse),
                              ),
                            ),
                          ),
                        if (isConnected)
                          Container(
                            width: 120 + (pulse * 30),
                            height: 120 + (pulse * 30),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withValues(
                                alpha: 0.4 * (1 - pulse),
                              ),
                            ),
                          ),
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: isConnected
                                  ? [AppColors.primary, const Color(0xFF8D1C26)]
                                  : [
                                      const Color(0xFF3A4B56),
                                      const Color(0xFF19232A),
                                    ],
                            ),
                            boxShadow: isConnected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primaryGlow,
                                      blurRadius: 30,
                                      spreadRadius: 5,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Icon(
                            isConnected
                                ? Icons.graphic_eq_rounded
                                : Icons.mic_off_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: AppDesignTokens.space12),
              Center(
                child: Text(
                  isConnected ? l10n.tapToPulse : realtime.remoteDescription,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isConnected
                        ? AppColors.success
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),

              const SizedBox(height: AppDesignTokens.space32),

              // Quick Stats
              Wrap(
                spacing: AppDesignTokens.space12,
                runSpacing: AppDesignTokens.space12,
                children: [
                  _MetricCard(
                    title: l10n.phaseLabel,
                    value: realtime.phase.name.toUpperCase(),
                  ),
                  _MetricCard(
                    title: l10n.roleLabel,
                    value: snapshot.role.name.toUpperCase(),
                  ),
                  _MetricCard(
                    title: l10n.connectionModeLabel,
                    value: snapshot.connectionMode.title,
                  ),
                  _MetricCard(
                    title: l10n.routeLabel,
                    value: widget.controller.configuration.audioRoute.name,
                  ),
                ],
              ),
              const SizedBox(height: AppDesignTokens.space18),

              // Audio Controls
              SectionCard(
                title: l10n.quickRoutesLabel,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppDesignTokens.space10,
                      runSpacing: AppDesignTokens.space10,
                      children: widget.controller.availableRoutes.map((route) {
                        final isSelected =
                            widget.controller.configuration.audioRoute == route;
                        return FilterChip(
                          label: Text(route.title),
                          selected: isSelected,
                          onSelected: widget.controller.busy
                              ? null
                              : (bool selected) =>
                                    widget.controller.applyAudioRoute(route),
                          selectedColor: isSelected
                              ? AppColors.primarySoft
                              : colorScheme.surfaceContainerHighest,
                          checkmarkColor: isSelected ? AppColors.primary : null,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppDesignTokens.space14),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton.tonalIcon(
                        onPressed: widget.controller.busy
                            ? null
                            : widget.controller.refreshRoutes,
                        icon: const Icon(Icons.bluetooth_searching_rounded),
                        label: Text(l10n.refreshOutputsLabel),
                      ),
                    ),
                    if (widget.controller.outputDevices.isNotEmpty) ...[
                      const SizedBox(height: AppDesignTokens.space14),
                      ...widget.controller.outputDevices.map(
                        (device) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppDesignTokens.space8,
                          ),
                          child: Text(
                            '${device.name} - ${device.typeLabel}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color:
                                  widget
                                          .controller
                                          .configuration
                                          .audioRoute
                                          .key ==
                                      device.routeKey
                                  ? Colors.white
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppDesignTokens.space18),

              HearingConsoleCard(controller: widget.controller),
              const SizedBox(height: AppDesignTokens.space18),

              // Bridge Configuration
              if (realtime.hostAddress != null)
                SectionCard(
                  title: l10n.bridgeConfigurationTitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l10n.bridgeHostLabel}: ${realtime.hostAddress}'),
                      Text(
                        '${l10n.bridgePortLabel}: ${realtime.hostPort ?? '-'}',
                      ),
                      Text(
                        '${l10n.bridgePairingLabel}: ${realtime.pairingCode ?? '-'}',
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: AppDesignTokens.space18),

              // Session Logs
              SectionCard(
                title: l10n.sessionLogs,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in realtime.logs.take(12))
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppDesignTokens.space8,
                        ),
                        child: Text(
                          line,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFFD1D9DE),
                          ),
                        ),
                      ),
                    if (realtime.logs.isEmpty)
                      Text(
                        l10n.noNetworkActivity,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppDesignTokens.space18),

              // Stop Button
              FilledButton.icon(
                onPressed: widget.controller.busy
                    ? null
                    : widget.controller.stopSession,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2A343C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDesignTokens.space16,
                  ),
                  textStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                icon: const Icon(Icons.stop_circle_outlined),
                label: Text(l10n.stopBtn),
              ),
              const SizedBox(height: AppDesignTokens.space40),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 160,
      child: Card(
        elevation: AppDesignTokens.elevationLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDesignTokens.radiusLarge),
          side: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppDesignTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: AppDesignTokens.space8),
              Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
