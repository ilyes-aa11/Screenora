import 'package:flutter/material.dart';

/// Screenora's design tokens, mirrored from the original CSS variables.
///
/// Read them anywhere with `context.colors`, e.g. `context.colors.accent`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.paper,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
    required this.accentDark,
    required this.accentSoft,
    required this.violetLine,
    required this.sage,
    required this.sageSoft,
    required this.warm,
    required this.warmSoft,
    required this.alert,
    required this.alertSoft,
    required this.track,
    required this.surfaceTint,
    required this.buttonInk,
    required this.buttonShadow,
    required this.ringCenter,
    required this.ringBackgroundA,
    required this.ringBackgroundB,
    required this.chartBar,
    required this.chartActive,
    required this.chartOver,
    required this.chartOverActive,
    required this.focusGradient,
    required this.focusGlow,
    required this.focusStar,
  });

  final Color canvas;
  final Color paper;
  final Color ink;
  final Color muted;
  final Color line;
  final Color accent;
  final Color accentDark;
  final Color accentSoft;
  final Color violetLine;
  final Color sage;
  final Color sageSoft;
  final Color warm;
  final Color warmSoft;
  final Color alert;
  final Color alertSoft;
  final Color track;
  final Color surfaceTint;
  final Color buttonInk;
  final Color buttonShadow;
  final Color ringCenter;
  final Color ringBackgroundA;
  final Color ringBackgroundB;
  final Color chartBar;
  final Color chartActive;
  final Color chartOver;
  final Color chartOverActive;
  final List<Color> focusGradient;
  final Color focusGlow;
  final Color focusStar;

  static const light = AppColors(
    canvas: Color(0xFFFAF8F4),
    paper: Color(0xFFFFFEFA),
    ink: Color(0xFF262238),
    muted: Color(0xFF625D72),
    line: Color(0xFFEAE6ED),
    accent: Color(0xFF5A43BD),
    accentDark: Color(0xFF46309F),
    accentSoft: Color(0xFFEEE9FA),
    violetLine: Color(0xFFE4DCEF),
    sage: Color(0xFF2E6755),
    sageSoft: Color(0xFFE5EFE7),
    warm: Color(0xFF944829),
    warmSoft: Color(0xFFFAEADC),
    alert: Color(0xFFB62043),
    alertSoft: Color(0xFFFFE8EE),
    track: Color(0xFFEDE7F3),
    surfaceTint: Color(0xFFF8F4FC),
    buttonInk: Color(0xFFFFFFFF),
    buttonShadow: Color(0xFF46309F),
    ringCenter: Color(0xFFFFFBFA),
    ringBackgroundA: Color(0xFFEDE4FA),
    ringBackgroundB: Color(0xFFFCF1E8),
    chartBar: Color(0xFFE0D5F4),
    chartActive: Color(0xFF7753CD),
    chartOver: Color(0xFFEA6786),
    chartOverActive: Color(0xFFC12950),
    focusGradient: [Color(0xFF2B2146), Color(0xFF372751), Color(0xFF513071)],
    focusGlow: Color(0xFFBC92F9),
    focusStar: Color(0xFFFBE8BC),
  );

  static const dark = AppColors(
    canvas: Color(0xFF101321),
    paper: Color(0xFF191E31),
    ink: Color(0xFFF3F1FD),
    muted: Color(0xFFB9BDD2),
    line: Color(0xFF303650),
    accent: Color(0xFFB6A7FF),
    accentDark: Color(0xFFD0C4FF),
    accentSoft: Color(0xFF322950),
    violetLine: Color(0xFF483F64),
    sage: Color(0xFF8EE8C9),
    sageSoft: Color(0xFF203D3D),
    warm: Color(0xFFFFD1A1),
    warmSoft: Color(0xFF48332F),
    alert: Color(0xFFFF97AD),
    alertSoft: Color(0xFF512737),
    track: Color(0xFF30364B),
    surfaceTint: Color(0xFF21243B),
    buttonInk: Color(0xFF201735),
    buttonShadow: Color(0xFF7C69BD),
    ringCenter: Color(0xFF203D45),
    ringBackgroundA: Color(0xFF1D2941),
    ringBackgroundB: Color(0xFF241D3D),
    chartBar: Color(0xFF53466F),
    chartActive: Color(0xFFB6A0F5),
    chartOver: Color(0xFFE64A73),
    chartOverActive: Color(0xFFFF90A6),
    focusGradient: [Color(0xFF221C40), Color(0xFF2B2255), Color(0xFF3A2E69)],
    focusGlow: Color(0xFFAA8AFC),
    focusStar: Color(0xFFB7F6E8),
  );

  /// The tokens never change at runtime, so copying returns the same palette.
  @override
  AppColors copyWith() => this;

  /// Light and dark palettes swap instantly rather than blending.
  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return t < 0.5 ? this : other;
  }
}

extension AppColorsContext on BuildContext {
  /// Shortcut for the active Screenora palette.
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
