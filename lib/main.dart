import 'package:flutter/material.dart';

import 'app/shero_ear_app.dart';
import 'features/session/application/session_controller.dart';
import 'features/settings/application/settings_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final settingsController = SettingsController();
  final sessionController = SessionController();

  runApp(
    SheroEarApp(
      settingsController: settingsController,
      sessionController: sessionController,
    ),
  );
}
