import 'package:flutter/material.dart';

import '../application/session_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/session_stage.dart';
import 'widgets/audio_lab_view.dart';
import 'widgets/device_hub_view.dart';
import 'widgets/home_dashboard_view.dart';
import 'widgets/join_session_view.dart';
import 'widgets/live_session_view.dart';
import 'widgets/setup_view.dart';

class SessionShell extends StatefulWidget {
  const SessionShell({
    super.key,
    required this.controller,
    required this.settingsController,
  });

  final SessionController controller;
  final SettingsController settingsController;

  @override
  State<SessionShell> createState() => _SessionShellState();
}

class _SessionShellState extends State<SessionShell> {
  @override
  void initState() {
    super.initState();
    widget.controller.bootstrap();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final child = switch (widget.controller.stage) {
          SessionStage.home => HomeDashboardView(
            controller: widget.controller,
            settingsController: widget.settingsController,
          ),
          SessionStage.deviceHub => DeviceHubView(
            controller: widget.controller,
          ),
          SessionStage.audioLab => AudioLabView(controller: widget.controller),
          SessionStage.hostSetup => SetupView(controller: widget.controller),
          SessionStage.joinSetup => JoinSessionView(
            controller: widget.controller,
          ),
          SessionStage.live => LiveSessionView(controller: widget.controller),
        };

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: child,
        );
      },
    );
  }
}
