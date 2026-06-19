import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sharoobi/l10n/app_localizations.dart';

import '../features/session/application/session_controller.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/session/presentation/session_shell.dart';

class SheroEarApp extends StatelessWidget {
  const SheroEarApp({
    super.key,
    required this.settingsController,
    required this.sessionController,
  });

  final SettingsController settingsController;
  final SessionController sessionController;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: const Color(0xFFD62828),
      primary: const Color(0xFFE63946),
      secondary: const Color(0xFF4CC9F0),
      surface: const Color(0xFF111315),
    );

    return ListenableBuilder(
      listenable: settingsController,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Shero Ear',
          locale: settingsController.locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en'), Locale('ar')],
          theme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: scheme,
            scaffoldBackgroundColor: const Color(0xFF090B0D),
            useMaterial3: true,
            textTheme: Typography.whiteMountainView.apply(
              bodyColor: Colors.white,
              displayColor: Colors.white,
              fontFamily: settingsController.locale.languageCode == 'ar'
                  ? 'Tajawal'
                  : null,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              foregroundColor: Colors.white,
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF11161A),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF2A343C)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF2A343C)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFE63946)),
              ),
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF14181C),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: Color(0xFF232A30)),
              ),
            ),
          ),
          home: SessionShell(
            controller: sessionController,
            settingsController: settingsController,
          ),
        );
      },
    );
  }
}
