import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:frontend/shared/theme/accent_color.dart';

const double _cornerRadius = 16;
const double _fieldRadius = 14;
const double _buttonRadius = 14;
const double _cardElevation = 1;
const double _focusedBorderWidth = 2;
const EdgeInsets _buttonPadding = EdgeInsets.symmetric(
  horizontal: 24,
  vertical: 14,
);

class AppTheme {
  AppTheme._();

  static ThemeData build(AccentColor accentColor, Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: accentColor.seedColor,
      brightness: brightness,
    );
    final baseTheme = ThemeData(useMaterial3: true, colorScheme: colorScheme);
    final textTheme = GoogleFonts.poppinsTextTheme(baseTheme.textTheme);
    final cornerShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_cornerRadius),
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_buttonRadius),
    );

    return baseTheme.copyWith(
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: _cardElevation,
        color: colorScheme.surfaceContainerHigh,
        clipBehavior: Clip.antiAlias,
        shape: cornerShape,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_fieldRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_fieldRadius),
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: _focusedBorderWidth,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: _buttonPadding,
          shape: buttonShape,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: _buttonPadding,
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: buttonShape),
      ),
      dialogTheme: DialogThemeData(shape: cornerShape),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: buttonShape,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.primaryContainer,
      ),
      drawerTheme: DrawerThemeData(backgroundColor: colorScheme.surface),
      chipTheme: ChipThemeData(shape: buttonShape),
    );
  }
}
