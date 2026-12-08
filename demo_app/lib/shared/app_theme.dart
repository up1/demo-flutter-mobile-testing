import 'package:flutter/material.dart';

@immutable
class StudioColors extends ThemeExtension<StudioColors> {
  const StudioColors({required this.success, required this.warning});

  final Color success;
  final Color warning;

  @override
  StudioColors copyWith({Color? success, Color? warning}) => StudioColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
  );

  @override
  StudioColors lerp(StudioColors? other, double amount) => other == null
      ? this
      : StudioColors(
          success: Color.lerp(success, other.success, amount) ?? success,
          warning: Color.lerp(warning, other.warning, amount) ?? warning,
        );
}

class AppTheme {
  static final light = _theme(Brightness.light);
  static final dark = _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    final light = brightness == Brightness.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF0037B0),
          brightness: brightness,
        ).copyWith(
          primary: light ? const Color(0xFF0037B0) : const Color(0xFFB7C4FF),
          onPrimary: light ? Colors.white : const Color(0xFF002682),
          surface: light ? const Color(0xFFFAF8FF) : const Color(0xFF11131B),
          onSurface: light ? const Color(0xFF1A1B23) : const Color(0xFFE2E1ED),
          surfaceContainerLowest: light
              ? Colors.white
              : const Color(0xFF1A1B23),
          surfaceContainerLow: light
              ? const Color(0xFFF3F2FE)
              : const Color(0xFF1E1F27),
        );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Geist',
      scaffoldBackgroundColor: scheme.surface,
    );
    return base.copyWith(
      textTheme: _textTheme(base.textTheme),
      extensions: [
        StudioColors(
          success: light ? const Color(0xFF15803D) : const Color(0xFF86EFAC),
          warning: light ? const Color(0xFF805600) : const Color(0xFFFFBA46),
        ),
      ],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        errorMaxLines: 3,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Geist',
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        indicatorColor: scheme.primaryContainer,
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base) => base.copyWith(
    headlineLarge: base.headlineLarge?.copyWith(
      fontFamily: 'SpaceGrotesk',
      fontSize: 30,
      fontWeight: FontWeight.w700,
      height: 1.2,
      letterSpacing: 0,
    ),
    headlineMedium: base.headlineMedium?.copyWith(
      fontFamily: 'SpaceGrotesk',
      fontSize: 28,
      fontWeight: FontWeight.w600,
      height: 1.2,
      letterSpacing: 0,
    ),
    titleLarge: base.titleLarge?.copyWith(
      fontFamily: 'SpaceGrotesk',
      fontSize: 20,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
    ),
    bodyLarge: base.bodyLarge?.copyWith(height: 1.5, letterSpacing: 0),
    bodyMedium: base.bodyMedium?.copyWith(height: 1.5, letterSpacing: 0),
  );
}
