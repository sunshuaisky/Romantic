import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final textTheme = ThemeData.light().textTheme.copyWith(
      displayLarge: _text(34, FontWeight.w900, AppColors.text),
      displayMedium: _text(34, FontWeight.w900, AppColors.text),
      headlineLarge: _text(30, FontWeight.w900, AppColors.text),
      headlineMedium: _text(19, FontWeight.w900, AppColors.text),
      headlineSmall: _text(19, FontWeight.w900, AppColors.text),
      titleLarge: _text(17, FontWeight.w800, AppColors.text),
      titleMedium: _text(15, FontWeight.w800, AppColors.text),
      titleSmall: _text(15, FontWeight.w800, AppColors.text),
      bodyLarge: _text(14, FontWeight.w600, AppColors.soft, height: 1.55),
      bodyMedium: _text(13, FontWeight.w700, AppColors.soft, height: 1.5),
      bodySmall: _text(12, FontWeight.w600, AppColors.muted, height: 1.45),
      labelLarge: _text(15, FontWeight.w900, AppColors.cream0),
      labelMedium: _text(12, FontWeight.w800, AppColors.soft),
      labelSmall: _text(10, FontWeight.w800, AppColors.muted),
    );

    const colorScheme = ColorScheme.light(
      primary: AppColors.strawberry,
      onPrimary: AppColors.cream0,
      primaryContainer: AppColors.strawberrySoft,
      onPrimaryContainer: AppColors.strawberryDeep,
      secondary: AppColors.peach,
      onSecondary: AppColors.text,
      secondaryContainer: AppColors.peachSoft,
      onSecondaryContainer: AppColors.text,
      tertiary: AppColors.mint,
      onTertiary: AppColors.text,
      tertiaryContainer: AppColors.mintSoft,
      onTertiaryContainer: AppColors.text,
      error: AppColors.dangerDeep,
      onError: AppColors.cream0,
      errorContainer: AppColors.dangerSoft,
      onErrorContainer: AppColors.dangerDeep,
      surface: AppColors.card,
      onSurface: AppColors.text,
      outline: AppColors.line,
      outlineVariant: AppColors.line2,
      shadow: Color(0x249A5848),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.cream0,
      canvasColor: AppColors.cream0,
      splashColor: AppColors.strawberry.withValues(alpha: 0.08),
      highlightColor: AppColors.strawberry.withValues(alpha: 0.04),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: _text(17, FontWeight.w800, AppColors.text),
        iconTheme: const IconThemeData(color: AppColors.text, size: 22),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.strawberryDeep,
          foregroundColor: AppColors.cream0,
          disabledBackgroundColor: AppColors.line,
          disabledForegroundColor: AppColors.muted,
          elevation: 0,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: _text(15, FontWeight.w800, AppColors.cream0),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.strawberryDeep,
          foregroundColor: AppColors.cream0,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: _text(15, FontWeight.w800, AppColors.cream0),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.strawberryDeep,
          side: const BorderSide(color: AppColors.strawberry, width: 1),
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: _text(15, FontWeight.w800, AppColors.strawberryDeep),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.strawberryDeep,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: _text(14, FontWeight.w800, AppColors.strawberryDeep),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cream1,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: _inputBorder(AppColors.line),
        enabledBorder: _inputBorder(AppColors.line),
        focusedBorder: _inputBorder(AppColors.strawberry, width: 1.5),
        errorBorder: _inputBorder(AppColors.dangerDeep),
        focusedErrorBorder: _inputBorder(AppColors.dangerDeep, width: 1.5),
        hintStyle: _text(14, FontWeight.w600, AppColors.soft),
        labelStyle: _text(14, FontWeight.w700, AppColors.soft),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: const BorderSide(color: AppColors.line),
        ),
        titleTextStyle: _text(20, FontWeight.w800, AppColors.text),
        contentTextStyle: _text(
          14,
          FontWeight.w600,
          AppColors.soft,
          height: 1.5,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentTextStyle: _text(14, FontWeight.w600, AppColors.cream0),
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.strawberrySoft,
        labelStyle: _text(12, FontWeight.w800, AppColors.strawberryDeep),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.strawberryDeep,
        foregroundColor: AppColors.cream0,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.strawberry,
        inactiveTrackColor: AppColors.strawberrySoft,
        thumbColor: AppColors.strawberry,
        overlayColor: AppColors.strawberry.withValues(alpha: 0.12),
        trackHeight: 4,
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.strawberry
              : AppColors.line,
        ),
        thumbColor: const WidgetStatePropertyAll(AppColors.cream0),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.strawberryDeep,
        unselectedLabelColor: AppColors.muted,
        indicatorColor: AppColors.strawberry,
        labelStyle: _text(14, FontWeight.w800, AppColors.strawberryDeep),
        unselectedLabelStyle: _text(14, FontWeight.w700, AppColors.muted),
      ),
    );
  }

  static TextStyle _text(
    double size,
    FontWeight weight,
    Color color, {
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'PingFang SC',
      fontFamilyFallback: const ['Microsoft YaHei', 'sans-serif'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
