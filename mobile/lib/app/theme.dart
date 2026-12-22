import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const small = 8.0;
  static const medium = 16.0;
  static const large = 32.0;
}

ThemeData buildTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF0B7A5B),
    brightness: brightness,
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
  ),
);
