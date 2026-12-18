import 'package:flutter/material.dart';

/// Token desain diambil dari prototipe treatment (Figma Variables).
class C {
  static const blue = Color(0xFF0B6CA3);
  static const blue50 = Color(0xFFE3F1FA);
  static const blue800 = Color(0xFF085B8B);
  static const blue900 = Color(0xFF064A73);
  static const green = Color(0xFF0B7A3E);
  static const green50 = Color(0xFFE6F4EC);
  static const red = Color(0xFFB3261E);
  static const red50 = Color(0xFFFDECEA);
  static const amber50 = Color(0xFFFFF4D6);
  static const amber800 = Color(0xFF7A4B00);
  static const bg = Color(0xFFF8F9FA);
  static const surface = Colors.white;
  static const n100 = Color(0xFFF2F4F5);
  static const n200 = Color(0xFFE1E5E8);
  static const n400 = Color(0xFF8A9199);
  static const n600 = Color(0xFF5C646C);
  static const n700 = Color(0xFF424950);
  static const n900 = Color(0xFF1B1F23);
  static const divider = Color(0xFF7C94A5);
  static const blueBorder = Color(0xFFC7E2F3);
  static const navy = Color(0xFF0B3A5C);
}

/// Area sentuh minimum prototipe (88 dp) dan teks minimum 16 dp.
const double kTap = 88;

class T {
  static const _f = 'Montserrat';
  static const title = TextStyle(fontFamily: _f, fontSize: 24, fontWeight: FontWeight.w700, color: C.n900, height: 1.3);
  static const h2 = TextStyle(fontFamily: _f, fontSize: 20, fontWeight: FontWeight.w700, color: C.n900, height: 1.4);
  static const body = TextStyle(fontFamily: _f, fontSize: 18, fontWeight: FontWeight.w500, color: C.n900, height: 1.5);
  static const bodyMuted = TextStyle(fontFamily: _f, fontSize: 16, fontWeight: FontWeight.w400, color: C.n600, height: 1.5);
  static const label = TextStyle(fontFamily: _f, fontSize: 16, fontWeight: FontWeight.w700, color: C.n700, height: 1.5);
  static const btn = TextStyle(fontFamily: _f, fontSize: 18, fontWeight: FontWeight.w700, height: 1.3);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      fontFamily: 'Montserrat',
      scaffoldBackgroundColor: C.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: C.blue, primary: C.blue, surface: C.surface),
      splashFactory: InkRipple.splashFactory,
    );
