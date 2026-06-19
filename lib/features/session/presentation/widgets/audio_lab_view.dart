import 'package:flutter/material.dart';
import '../../application/session_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/common_widgets.dart';
import 'hearing_console_card.dart';

class AudioLabView extends StatelessWidget {
  const AudioLabView({super.key, required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              Row(
                children: [
                  _IconButton(
                    icon: Icons.arrow_back_rounded,
                    onPressed: controller.goHome,
                  ),
                  const SizedBox(width: AppDesignTokens.space8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Audio Lab',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppDesignTokens.space4),
                        Text(
                          'Tune the live hearing profile, output route, and readiness before you host or join.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textMuted,
                            height: AppDesignTokens.lineHeightNormal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDesignTokens.space20),

              HearingConsoleCard(controller: controller),
              const SizedBox(height: AppDesignTokens.space16),

              SectionCard(
                title: 'Route Studio',
                subtitle: 'Select your preferred audio output.',
                child: Wrap(
                  spacing: AppDesignTokens.space10,
                  runSpacing: AppDesignTokens.space10,
                  children: controller.availableRoutes.map((route) {
                    final isSelected =
                        controller.configuration.audioRoute == route;
                    return FilterChip(
                      label: Text(route.title),
                      selected: isSelected,
                      onSelected: controller.busy
                          ? null
                          : (bool selected) {
                              controller.applyAudioRoute(route);
                            },
                      selectedColor: isSelected
                          ? AppColors.primarySoft
                          : colorScheme.surfaceContainerHighest,
                      checkmarkColor: isSelected ? AppColors.primary : null,
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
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
