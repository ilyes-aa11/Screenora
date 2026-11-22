import 'package:flutter/material.dart';

const background = Color(0xff0b1326);
const surface = Color(0xff171f33);
const raised = Color(0xff222a3d);
const ink = Color(0xffdae2fd);
const muted = Color(0xffa9b8c9);
const mint = Color(0xff4edea3);
const emerald = Color(0xff10b981);
const violet = Color(0xffd0bcff);
const amber = Color(0xffffb95f);
const coral = Color(0xffffb4ab);

ThemeData screenoraTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: mint,
      onPrimary: Color(0xff003824),
      secondary: violet,
      surface: surface,
      onSurface: ink,
      error: coral,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: ink,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Color(0xff10192c),
      indicatorColor: raised,
      height: 66,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xff060e20),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
    ),
    dividerColor: raised,
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      titleLarge: base.textTheme.titleLarge!.copyWith(
        fontFamily: 'Plus Jakarta Sans',
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: base.textTheme.headlineMedium!.copyWith(
        fontFamily: 'Plus Jakarta Sans',
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
