import 'package:flutter/material.dart';

class Palette {
  static const background = Color(0xFFF5F6FB);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF111524);
  static const inkSoft = Color(0xFF6A7387);
  static const line = Color(0xFFE6E9F2);
  static const primary = Color(0xFF3F51E0);
  static const primaryDeep = Color(0xFF232A6B);
  static const animals = Color(0xFFF2802E);
  static const fruits = Color(0xFF16A34A);
  static const gold = Color(0xFFF4B740);
  static const danger = Color(0xFFE2564B);

  static const cardBackGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2A3270), Color(0xFF161B3F)],
  );

  static const pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), Color(0xFFEFF1FA)],
  );
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'Tajawal',
    colorScheme: ColorScheme.fromSeed(
      seedColor: Palette.primary,
      primary: Palette.primary,
      surface: Palette.surface,
    ),
    scaffoldBackgroundColor: Palette.background,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Palette.ink,
      displayColor: Palette.ink,
      fontFamily: 'Tajawal',
    ),
    splashFactory: InkSparkle.splashFactory,
  );
}

Color accentOf(String name) => name == 'animals' ? Palette.animals : Palette.fruits;
