import 'package:flutter_test/flutter_test.dart';

import 'package:sharoobi/app/shero_ear_app.dart';
import 'package:sharoobi/features/session/application/session_controller.dart';
import 'package:sharoobi/features/settings/application/settings_controller.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(SheroEarApp(
      sessionController: SessionController(),
      settingsController: SettingsController(),
    ));

    // Wait and verify
    await tester.pump();
  });
}
