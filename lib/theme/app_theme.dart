import 'package:flutter/material.dart';

/// The app's small palette. Everything is ink on paper; red is for errors only.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.paper,
    required this.ink,
    required this.muted,
    required this.faint,
    required this.line,
    required this.error,
  });

  final Color paper;
  final Color ink;

  /// Secondary text: descriptions, labels.
  final Color muted;

  /// Tertiary text: metadata, hints.
  final Color faint;
  final Color line;
  final Color error;

  static const light = AppColors(
    paper: Color(0xFFFFFFFF),
    ink: Color(0xFF111111),
    muted: Color(0xFF5F5F5F),
    faint: Color(0xFF6B6B6B),
    line: Color(0xFFE8E8E8),
    error: Color(0xFFB42318),
  );

  static const dark = AppColors(
    paper: Color(0xFF0C0C0C),
    ink: Color(0xFFF2F2F2),
    muted: Color(0xFFA3A3A3),
    faint: Color(0xFF949494),
    line: Color(0xFF262626),
    error: Color(0xFFFF8A7A),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      paper: Color.lerp(paper, other.paper, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
      line: Color.lerp(line, other.line, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static final ThemeData light = _build(AppColors.light, Brightness.light);
  static final ThemeData dark = _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      fontFamily: 'Geist',
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.ink,
        brightness: brightness,
        primary: c.ink,
        onPrimary: c.paper,
        surface: c.paper,
        onSurface: c.ink,
        error: c.error,
      ),
      scaffoldBackgroundColor: c.paper,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.ink,
        selectionHandleColor: c.ink,
        selectionColor: c.ink.withValues(alpha: 0.18),
      ),
      extensions: [c],
    );
  }
}

/// Text style with the line height given in logical pixels, as in the design.
TextStyle textStyle(
  double size,
  double lineHeight,
  Color color, {
  FontWeight weight = FontWeight.w400,
  double tracking = 0,
}) {
  return TextStyle(
    fontSize: size,
    height: lineHeight / size,
    color: color,
    fontWeight: weight,
    letterSpacing: size * tracking,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
