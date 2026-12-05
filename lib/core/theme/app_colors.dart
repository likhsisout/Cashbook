import 'package:flutter/material.dart';

enum MaterialPalette {
  emerald,
  sky,
  blue,
  teal,
  purple,
  indigo,
  rose,
  orange,
  amber,
}

extension MaterialPaletteX on MaterialPalette {
  String get label {
    switch (this) {
      case MaterialPalette.emerald:
        return 'Emerald';
      case MaterialPalette.sky:
        return 'Sky Blue';
      case MaterialPalette.blue:
        return 'Blue';
      case MaterialPalette.teal:
        return 'Teal';
      case MaterialPalette.purple:
        return 'Purple';
      case MaterialPalette.indigo:
        return 'Indigo';
      case MaterialPalette.rose:
        return 'Rose';
      case MaterialPalette.orange:
        return 'Orange';
      case MaterialPalette.amber:
        return 'Amber';
    }
  }

  Color get seed {
    switch (this) {
      case MaterialPalette.emerald:
        return const Color(0xFF0F6B4F);
      case MaterialPalette.sky:
        return const Color(0xFF0284C7);
      case MaterialPalette.blue:
        return const Color(0xFF315CBE);
      case MaterialPalette.teal:
        return const Color(0xFF0D9488);
      case MaterialPalette.purple:
        return const Color(0xFF7354B4);
      case MaterialPalette.indigo:
        return const Color(0xFF4F46E5);
      case MaterialPalette.rose:
        return const Color(0xFFA94767);
      case MaterialPalette.orange:
        return const Color(0xFFEA580C);
      case MaterialPalette.amber:
        return const Color(0xFF9A6410);
    }
  }
}

enum AppBackdrop { plain, mist, skyMist, lavender, oceanDusk }

extension AppBackdropX on AppBackdrop {
  String get label {
    switch (this) {
      case AppBackdrop.plain:
        return 'Plain';
      case AppBackdrop.mist:
        return 'Mist';
      case AppBackdrop.skyMist:
        return 'Sky Mist';
      case AppBackdrop.lavender:
        return 'Lavender';
      case AppBackdrop.oceanDusk:
        return 'Ocean Dusk';
    }
  }

  List<Color> gradientColors(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    switch (this) {
      case AppBackdrop.plain:
        return isDark
            ? const [AppColors.darkBackground, AppColors.darkBackground]
            : const [AppColors.lightBackground, AppColors.lightBackground];
      case AppBackdrop.mist:
        return isDark
            ? const [Color(0xFF0A110F), Color(0xFF0F1B18), Color(0xFF0A0F13)]
            : const [Color(0xFFF3F8F6), Color(0xFFE4F0EB), Color(0xFFECF3F7)];
      case AppBackdrop.skyMist:
        return isDark
            ? const [Color(0xFF09101B), Color(0xFF0D1A2B), Color(0xFF090F18)]
            : const [Color(0xFFF0F6FF), Color(0xFFDCEBFF), Color(0xFFE9F2FF)];
      case AppBackdrop.lavender:
        return isDark
            ? const [Color(0xFF100D1B), Color(0xFF181329), Color(0xFF0D0B14)]
            : const [Color(0xFFF4F1FC), Color(0xFFE6DDFB), Color(0xFFDCD3F8)];
      case AppBackdrop.oceanDusk:
        return isDark
            ? const [Color(0xFF081414), Color(0xFF0C1E1D), Color(0xFF09121A)]
            : const [Color(0xFFECF9F6), Color(0xFFD5F1EB), Color(0xFFE1EFF8)];
    }
  }
}

class AppColors {
  AppColors._();

  static const lightBackground = Color(0xFFF4F6F5);
  static const lightCard = Color(0xFFFFFFFF);
  static const darkBackground = Color(0xFF0B0F0E);
  static const darkCard = Color(0xFF121615);

  static MaterialPalette materialFromStorage(String? value) {
    for (final item in MaterialPalette.values) {
      if (item.name == value) return item;
    }
    return MaterialPalette.emerald;
  }

  static AppBackdrop backdropFromStorage(String? value) {
    for (final item in AppBackdrop.values) {
      if (item.name == value) return item;
    }
    return AppBackdrop.mist;
  }
}

class AppSemanticColors {
  AppSemanticColors._();

  static Color income(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF50C99D)
        : const Color(0xFF11875D);
  }

  static Color expense(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFF8484)
        : const Color(0xFFD34A4A);
  }

  static Color savings(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF67B8FF)
        : const Color(0xFF287BB8);
  }

  static Color warning(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFFFFC75A)
        : const Color(0xFFB77916);
  }
}
