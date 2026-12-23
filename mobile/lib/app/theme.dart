import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const tiny = 4.0;
  static const small = 8.0;
  static const cardGap = 12.0;
  static const medium = 16.0;
  static const section = 24.0;
  static const large = 32.0;
}

abstract final class AppRadius {
  static const badge = 8.0;
  static const field = 12.0;
  static const card = 16.0;
  static const dialog = 24.0;
}

abstract final class AppFonts {
  /// Sarlavha, ism, narx.
  static const display = 'Wix Madefor Display';
  static const body = 'Instrument Sans';

  /// Davlat raqami va koordinata.
  static const mono = 'Spline Sans Mono';

  /// [body] va [mono] da kirill harflari yo'q, ruscha matn shundan olinadi.
  static const cyrillicFallback = [display];
}

const _light = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF0B7A5B),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFD9F2E6),
  onPrimaryContainer: Color(0xFF003828),
  secondary: Color(0xFF904D00),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFFFEDE3),
  onSecondaryContainer: Color(0xFF6E3900),
  tertiary: Color(0xFF883C34),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFFFE9E6),
  onTertiaryContainer: Color(0xFF5B1A15),
  error: Color(0xFFBA1A1A),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF93000A),
  surface: Color(0xFFF6FAF6),
  onSurface: Color(0xFF181D1A),
  surfaceDim: Color(0xFFD7DBD7),
  surfaceBright: Color(0xFFFFFFFF),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFF0F5F0),
  surfaceContainer: Color(0xFFEBEFEA),
  surfaceContainerHigh: Color(0xFFE5E9E5),
  surfaceContainerHighest: Color(0xFFDFE4DF),
  onSurfaceVariant: Color(0xFF3E4944),
  outline: Color(0xFF6E7A73),
  outlineVariant: Color(0xFFBDC9C2),
  inverseSurface: Color(0xFF2D322F),
  onInverseSurface: Color(0xFFEDF2ED),
  inversePrimary: Color(0xFF7CD8B3),
  surfaceTint: Colors.transparent,
);

const _dark = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF7CD8B3),
  onPrimary: Color(0xFF003828),
  primaryContainer: Color(0xFF0B7A5B),
  onPrimaryContainer: Color(0xFFA7FFDA),
  secondary: Color(0xFFFFB77D),
  onSecondary: Color(0xFF4D2600),
  secondaryContainer: Color(0xFFD97707),
  onSecondaryContainer: Color(0xFF3C1C00),
  tertiary: Color(0xFFFFB4AA),
  onTertiary: Color(0xFF5B1A15),
  tertiaryContainer: Color(0xFFA6534A),
  onTertiaryContainer: Color(0xFFFFE9E6),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF101412),
  onSurface: Color(0xFFDFE4DF),
  surfaceDim: Color(0xFF101412),
  surfaceBright: Color(0xFF353A37),
  surfaceContainerLowest: Color(0xFF0A0F0D),
  surfaceContainerLow: Color(0xFF181D1A),
  surfaceContainer: Color(0xFF1C211E),
  surfaceContainerHigh: Color(0xFF262B28),
  surfaceContainerHighest: Color(0xFF313633),
  onSurfaceVariant: Color(0xFFBDC9C2),
  outline: Color(0xFF88938D),
  outlineVariant: Color(0xFF3E4944),
  inverseSurface: Color(0xFFDFE4DF),
  onInverseSurface: Color(0xFF2D322F),
  inversePrimary: Color(0xFF006C4F),
  surfaceTint: Colors.transparent,
);

/// Material rollarida yo'q ma'nolar: karta, narx, muvaffaqiyat, yulduz.
extension AppColors on ColorScheme {
  bool get _isLight => brightness == Brightness.light;

  Color get card => _isLight ? surfaceContainerLowest : surfaceContainerLow;
  Color get price => _isLight ? secondaryContainer : surfaceContainerHigh;
  Color get onPrice => _isLight ? onSecondaryContainer : secondary;
  Color get success => _isLight ? const Color(0xFFE8F4EC) : primaryContainer;
  Color get onSuccess =>
      _isLight ? const Color(0xFF00513B) : onPrimaryContainer;
  Color get star => _isLight ? const Color(0xFFD97707) : secondary;
}

extension AppTextStyles on TextTheme {
  TextStyle get mono => bodyMedium!.copyWith(
    fontFamily: AppFonts.mono,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );
}

TextStyle _text(
  String family,
  double size,
  double lineHeight,
  FontWeight weight, [
  double letterSpacing = 0,
]) => TextStyle(
  fontFamily: family,
  fontFamilyFallback: AppFonts.cyrillicFallback,
  fontSize: size,
  height: lineHeight / size,
  fontWeight: weight,
  letterSpacing: letterSpacing,
  // Narx va vaqt raqamlari ustma-ust tekis tursin.
  fontFeatures: const [FontFeature.tabularFigures()],
);

final _texts = TextTheme(
  displaySmall: _text(AppFonts.display, 30, 36, FontWeight.w700, -0.4),
  headlineMedium: _text(AppFonts.display, 24, 30, FontWeight.w700, -0.25),
  headlineSmall: _text(AppFonts.display, 20, 26, FontWeight.w700, -0.15),
  titleLarge: _text(AppFonts.display, 18, 24, FontWeight.w600),
  titleMedium: _text(AppFonts.body, 16, 22, FontWeight.w600),
  titleSmall: _text(AppFonts.body, 14, 20, FontWeight.w600),
  bodyLarge: _text(AppFonts.body, 16, 24, FontWeight.w400),
  bodyMedium: _text(AppFonts.body, 14, 20, FontWeight.w400, 0.1),
  bodySmall: _text(AppFonts.body, 12, 16, FontWeight.w400, 0.2),
  labelLarge: _text(AppFonts.body, 15, 20, FontWeight.w600, 0.1),
  labelMedium: _text(AppFonts.body, 13, 18, FontWeight.w600, 0.15),
  labelSmall: _text(AppFonts.body, 12, 16, FontWeight.w500, 0.2),
);

ThemeData buildTheme(Brightness brightness) {
  final colors = brightness == Brightness.light ? _light : _dark;
  final divider = BorderSide(color: colors.outlineVariant);
  return ThemeData(
    colorScheme: colors,
    fontFamily: AppFonts.body,
    fontFamilyFallback: AppFonts.cyrillicFallback,
    textTheme: _texts,
    scaffoldBackgroundColor: colors.surface,
    dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.card,
      foregroundColor: colors.onSurface,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: _texts.headlineSmall!.copyWith(color: colors.onSurface),
      shape: Border(bottom: divider),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorSize: TabBarIndicatorSize.tab,
      dividerHeight: 0, // chiziqni AppBar chizadi
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.tiny),
      labelStyle: _texts.labelLarge,
      unselectedLabelStyle: _texts.labelLarge,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.card,
      indicatorColor: colors.primaryContainer,
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(_texts.labelSmall),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? colors.onPrimaryContainer
              : colors.onSurfaceVariant,
        ),
      ),
    ),
    inputDecorationTheme: _inputTheme(colors),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
        textStyle: _texts.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
        backgroundColor: colors.card,
        side: divider,
        textStyle: _texts.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: _texts.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      elevation: 0,
      highlightElevation: 0,
      shape: const StadiumBorder(),
      extendedTextStyle: _texts.labelLarge,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.card,
      side: divider,
      shape: const StadiumBorder(),
      labelStyle: _texts.labelMedium!.copyWith(color: colors.onSurface),
      iconTheme: IconThemeData(color: colors.primary, size: 18),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.card,
      insetPadding: const EdgeInsets.all(AppSpacing.medium),
      titleTextStyle: _texts.headlineSmall!.copyWith(color: colors.onSurface),
      contentTextStyle: _texts.bodyMedium!.copyWith(
        color: colors.onSurfaceVariant,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.dialog),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.card,
      dragHandleColor: colors.outlineVariant,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.dialog),
        ),
      ),
    ),
  );
}

InputDecorationTheme _inputTheme(ColorScheme colors) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecorationTheme(
    filled: true,
    fillColor: colors.card,
    contentPadding: const EdgeInsets.all(AppSpacing.medium - 2),
    hintStyle: _texts.bodyLarge!.copyWith(color: colors.outline),
    helperStyle: _texts.bodyMedium!.copyWith(color: colors.onSurfaceVariant),
    helperMaxLines: 2,
    errorMaxLines: 2,
    border: border(colors.outline),
    enabledBorder: border(colors.outline),
    focusedBorder: border(colors.primary, 2),
    errorBorder: border(colors.error),
    focusedErrorBorder: border(colors.error, 2),
  );
}
