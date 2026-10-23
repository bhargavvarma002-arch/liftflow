import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/app/theme/app_radii.dart';

abstract final class AppTheme {
  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.neonLime,
      onPrimary: AppColors.onLime,
      primaryContainer: AppColors.limeContainer,
      onPrimaryContainer: AppColors.neonLime,
      secondary: AppColors.accentPurple,
      onSecondary: AppColors.background,
      secondaryContainer: AppColors.purpleContainer,
      onSecondaryContainer: AppColors.accentPurple,
      error: AppColors.danger,
      onError: AppColors.background,
      errorContainer: AppColors.dangerContainer,
      onErrorContainer: AppColors.danger,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      outline: AppColors.divider,
      outlineVariant: AppColors.surfaceHighest,
    );

    final baseTextTheme = Typography.material2021().white;
    final textTheme = baseTextTheme
        .copyWith(
          displaySmall: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 34,
            height: 0.98,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.3,
          ),
          headlineLarge: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 30,
            height: 1.06,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
          headlineMedium: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 25,
            height: 1.1,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
          titleLarge: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 19,
            height: 1.2,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            height: 1.25,
            fontWeight: FontWeight.w700,
          ),
          bodyLarge: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            height: 1.45,
            fontWeight: FontWeight.w500,
          ),
          bodyMedium: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.45,
            fontWeight: FontWeight.w500,
          ),
          bodySmall: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            height: 1.35,
            fontWeight: FontWeight.w500,
          ),
          labelLarge: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
          labelSmall: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        )
        .apply(fontFamily: 'Roboto');

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.canvas,
      cardColor: AppColors.surface,
      dividerColor: AppColors.divider,
      splashFactory: InkSparkle.splashFactory,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontFamily: 'Roboto',
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(56)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppColors.surfaceHighest;
            }
            if (states.contains(WidgetState.pressed)) {
              return AppColors.neonLimePressed;
            }
            return AppColors.neonLime;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return AppColors.textMuted;
            }
            return AppColors.onLime;
          }),
          overlayColor: const WidgetStatePropertyAll(Color(0x14000000)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.input),
            ),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: 'Roboto',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.neonLime,
          minimumSize: const Size(44, 44),
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.input),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size(44, 44),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: const BorderSide(color: AppColors.neonLime, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.neonLime,
        linearTrackColor: AppColors.surfaceHighest,
        circularTrackColor: AppColors.surfaceHighest,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: AppColors.canvas,
        indicatorColor: AppColors.limeContainer,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            color: states.contains(WidgetState.selected)
                ? AppColors.neonLime
                : AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.neonLime
                : AppColors.textMuted,
            size: 23,
          );
        }),
      ),
      extensions: const [LiftFlowThemeTokens()],
    );
  }
}

@immutable
class LiftFlowThemeTokens extends ThemeExtension<LiftFlowThemeTokens> {
  const LiftFlowThemeTokens({
    this.metricTextStyle = const TextStyle(
      color: AppColors.textPrimary,
      fontSize: 30,
      height: 1,
      fontWeight: FontWeight.w800,
      fontFeatures: [FontFeature.tabularFigures()],
    ),
    this.heroGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF272B20), Color(0xFF1B1C21)],
    ),
  });

  final TextStyle metricTextStyle;
  final Gradient heroGradient;

  @override
  LiftFlowThemeTokens copyWith({
    TextStyle? metricTextStyle,
    Gradient? heroGradient,
  }) {
    return LiftFlowThemeTokens(
      metricTextStyle: metricTextStyle ?? this.metricTextStyle,
      heroGradient: heroGradient ?? this.heroGradient,
    );
  }

  @override
  LiftFlowThemeTokens lerp(
    covariant ThemeExtension<LiftFlowThemeTokens>? other,
    double t,
  ) {
    if (other is! LiftFlowThemeTokens) {
      return this;
    }
    return LiftFlowThemeTokens(
      metricTextStyle: TextStyle.lerp(
        metricTextStyle,
        other.metricTextStyle,
        t,
      )!,
      heroGradient: Gradient.lerp(heroGradient, other.heroGradient, t)!,
    );
  }
}
