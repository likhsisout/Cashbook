import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/app_backdrop.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData lightTheme({
    required Color seed,
    ColorScheme? dynamicScheme,
    AppBackdrop backdrop = AppBackdrop.mist,
  }) {
    final scheme =
        (dynamicScheme ??
                ColorScheme.fromSeed(
                  seedColor: seed,
                  brightness: Brightness.light,
                ))
            .copyWith(
              surface: AppColors.lightCard,
              error: const Color(0xFFD34A4A),
            );

    return _base(
      scheme: scheme,
      background: AppColors.lightBackground,
      card: AppColors.lightCard,
      dark: false,
      backdrop: backdrop,
    );
  }

  static ThemeData darkTheme({
    required Color seed,
    ColorScheme? dynamicScheme,
    AppBackdrop backdrop = AppBackdrop.mist,
  }) {
    final scheme =
        (dynamicScheme ??
                ColorScheme.fromSeed(
                  seedColor: seed,
                  brightness: Brightness.dark,
                ))
            .copyWith(
              surface: AppColors.darkCard,
              error: const Color(0xFFFF8484),
            );

    return _base(
      scheme: scheme,
      background: AppColors.darkBackground,
      card: AppColors.darkCard,
      dark: true,
      backdrop: backdrop,
    );
  }

  static ThemeData _base({
    required ColorScheme scheme,
    required Color background,
    required Color card,
    required bool dark,
    required AppBackdrop backdrop,
  }) {
    final hasGradient = backdrop != AppBackdrop.plain;
    final cardSurface = hasGradient
        ? (dark
              ? const Color(0xFF151B19).withValues(alpha: 0.86)
              : Colors.white.withValues(alpha: 0.88))
        : card;
    final cardBorder = hasGradient
        ? (dark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.70))
        : (dark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04));

    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: hasGradient ? Colors.transparent : background,
      extensions: [AppBackdropTheme(backdrop: backdrop)],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _BackdropPageTransitionsBuilder(),
          TargetPlatform.iOS: _BackdropPageTransitionsBuilder(),
          TargetPlatform.linux: _BackdropPageTransitionsBuilder(),
          TargetPlatform.macOS: _BackdropPageTransitionsBuilder(),
          TargetPlatform.windows: _BackdropPageTransitionsBuilder(),
        },
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardSurface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: cardBorder),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: hasGradient ? Colors.transparent : background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: card,
        indicatorColor: scheme.primary.withValues(alpha: 0.13),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            fontSize: 12.5,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : dark
                ? const Color(0xFF96A19D)
                : const Color(0xFF6F7774),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: dark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.05),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.3),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: scheme.primary.withValues(alpha: 0.12),
        side: BorderSide(
          color: dark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.05),
        ),
        shape: const StadiumBorder(),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerColor: dark
          ? Colors.white.withValues(alpha: 0.07)
          : Colors.black.withValues(alpha: 0.06),
      textTheme: TextTheme(
        headlineSmall: const TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.7,
        ),
        titleLarge: const TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
        titleMedium: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleSmall: const TextStyle(fontWeight: FontWeight.w700),
        bodySmall: TextStyle(
          color: dark ? const Color(0xFF96A19D) : const Color(0xFF6F7774),
        ),
      ),
    );

    // Tabular figures keep amounts aligned and stop totals from shifting
    // width as digits change.
    return theme.copyWith(
      textTheme: _withTabularFigures(theme.textTheme),
      primaryTextTheme: _withTabularFigures(theme.primaryTextTheme),
    );
  }

  static TextTheme _withTabularFigures(TextTheme base) {
    const features = [FontFeature.tabularFigures()];
    TextStyle? apply(TextStyle? style) =>
        style?.copyWith(fontFeatures: features);

    return base.copyWith(
      displayLarge: apply(base.displayLarge),
      displayMedium: apply(base.displayMedium),
      displaySmall: apply(base.displaySmall),
      headlineLarge: apply(base.headlineLarge),
      headlineMedium: apply(base.headlineMedium),
      headlineSmall: apply(base.headlineSmall),
      titleLarge: apply(base.titleLarge),
      titleMedium: apply(base.titleMedium),
      titleSmall: apply(base.titleSmall),
      bodyLarge: apply(base.bodyLarge),
      bodyMedium: apply(base.bodyMedium),
      bodySmall: apply(base.bodySmall),
      labelLarge: apply(base.labelLarge),
      labelMedium: apply(base.labelMedium),
      labelSmall: apply(base.labelSmall),
    );
  }
}

class _BackdropPageTransitionsBuilder extends PageTransitionsBuilder {
  const _BackdropPageTransitionsBuilder();

  static const _delegate = FadeForwardsPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _delegate.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      AppBackdropBackground(child: child),
    );
  }
}
