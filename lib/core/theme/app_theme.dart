import 'package:flutter/material.dart';

/// Tema de la app. Botones grandes para poder usarlos con guantes.
abstract final class AppTheme {
  static const _buttonMinSize = Size(double.infinity, 72);
  static const _buttonText = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );

  static ThemeData get light => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: _buttonMinSize,
        textStyle: _buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(88, 56),
        textStyle: _buttonText,
      ),
    ),
  );
}
