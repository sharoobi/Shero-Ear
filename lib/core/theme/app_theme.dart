import 'package:flutter/material.dart';

/// Design token system for consistent spacing, radius, elevation, and typography.
class AppDesignTokens {
  // MARK: - Spacing Scale (8px grid)
  static const double space2 = 2;
  static const double space4 = 4;
  static const double space6 = 6;
  static const double space8 = 8;
  static const double space10 = 10;
  static const double space12 = 12;
  static const double space14 = 14;
  static const double space16 = 16;
  static const double space18 = 18;
  static const double space20 = 20;
  static const double space22 = 22;
  static const double space24 = 24;
  static const double space28 = 28;
  static const double space32 = 32;
  static const double space40 = 40;
  static const double space48 = 48;
  static const double space64 = 64;

  // MARK: - Border Radius
  static const double radiusSmall = 12;
  static const double radiusMedium = 16;
  static const double radiusLarge = 20;
  static const double radiusXLarge = 24;
  static const double radiusXXLarge = 28;
  static const double radiusPill = 999;

  // MARK: - Elevation / Shadow
  static const double elevationNone = 0;
  static const double elevationLow = 4;
  static const double elevationMedium = 8;
  static const double elevationHigh = 16;

  // MARK: - Icon Sizes
  static const double iconSmall = 18;
  static const double iconMedium = 24;
  static const double iconLarge = 32;
  static const double iconXLarge = 48;

  // MARK: - Touch Target (Material minimum 48x48)
  static const double touchTargetMin = 48;
  static const double touchTargetSmall = 44;
  static const double touchTargetMedium = 56;

  // MARK: - Typography Scale
  static const double fontSizeXS = 10;
  static const double fontSizeS = 12;
  static const double fontSizeM = 14;
  static const double fontSizeL = 16;
  static const double fontSizeXL = 18;
  static const double fontSizeXXL = 22;
  static const double fontSizeXXXL = 28;

  // MARK: - Line Heights
  static const double lineHeightTight = 1.2;
  static const double lineHeightNormal = 1.4;
  static const double lineHeightRelaxed = 1.6;

  // MARK: - Animation Durations
  static const Duration durationShort = Duration(milliseconds: 150);
  static const Duration durationMedium = Duration(milliseconds: 220);
  static const Duration durationLong = Duration(milliseconds: 350);

  // MARK: - Common Edge Insets
  static const EdgeInsets paddingAllSmall = EdgeInsets.all(space8);
  static const EdgeInsets paddingAllMedium = EdgeInsets.all(space12);
  static const EdgeInsets paddingAllLarge = EdgeInsets.all(space16);
  static const EdgeInsets paddingAllXLarge = EdgeInsets.all(space20);

  static const EdgeInsets paddingHorizontalMedium = EdgeInsets.symmetric(
    horizontal: space12,
  );
  static const EdgeInsets paddingHorizontalLarge = EdgeInsets.symmetric(
    horizontal: space16,
  );
  static const EdgeInsets paddingVerticalSmall = EdgeInsets.symmetric(
    vertical: space8,
  );
  static const EdgeInsets paddingVerticalMedium = EdgeInsets.symmetric(
    vertical: space12,
  );
}

/// Color palette based on the app's existing colors but organized systematically.
class AppColors {
  // MARK: - Background Gradient Colors
  static const Color bgGradientTop = Color(0xFF13181D);
  static const Color bgGradientMiddle = Color(0xFF0B0F14);
  static const Color bgGradientBottom = Color(0xFF07090C);

  // MARK: - Surface Colors
  static const Color surfacePrimary = Color(0xFF14181C);
  static const Color surfaceSecondary = Color(0xFF18212C);
  static const Color surfaceTertiary = Color(0xFF1B2430);
  static const Color surfaceRaised = Color(0xFF20262B);

  // MARK: - Primary Brand Color (Red)
  static const Color primary = Color(0xFFE63946);
  static const Color primarySoft = Color(0x33E63946); // 20% opacity
  static const Color primaryGlow = Color(0x80E63946); // 50% opacity

  // MARK: - Secondary Brand Color (Blue)
  static const Color secondary = Color(0xFF4CC9F0);
  static const Color secondarySoft = Color(0x334CC9F0);

  // MARK: - Text Colors
  static const Color textPrimary = Color(0xFFF5F7FA);
  static const Color textSecondary = Color(0xFFB4BFCC);
  static const Color textTertiary = Color(0xFF7D8896);
  static const Color textMuted = Color(0xFFB5C0C7);

  // MARK: - Semantic Colors
  static const Color success = Color(0xFF57CC99);
  static const Color successBg = Color(0x1A57CC99);
  static const Color successBorder = Color(0x3357CC99);

  static const Color warning = Color(0xFFF6C453);
  static const Color warningBg = Color(0x1AF6C453);
  static const Color warningBorder = Color(0x33F6C453);
  static const Color warningText = Color(0xFFF6C453);

  static const Color error = Color(0xFFE63946);
  static const Color errorBg = Color(0x1AE63946);
  static const Color errorBorder = Color(0x33E63946);
  static const Color errorText = Color(0xFFFFC9CE);

  // MARK: - Outline & Borders
  static const Color outline = Color(0xFF273241);
  static const Color outlineVariant = Color(0xFF2A343C);

  // MARK: - Interactive States
  static const Color inputFill = Color(0xFF101720);
  static const Color disabled = Color(0xFF5A6770);
}

/// Centralized TextTheme for consistent typography.
class AppTextStyles {
  static TextTheme get textTheme {
    return const TextTheme(
      // Display styles
      displaySmall: TextStyle(
        fontSize: 57,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.12,
      ),
      // Headline styles
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        height: 1.3,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        height: 1.3,
      ),
      // Title styles
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        height: 1.35,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        height: 1.4,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.4,
      ),
      // Body styles
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.4,
      ),
      // Label styles
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.4,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        height: 1.4,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        height: 1.3,
      ),
    );
  }
}
