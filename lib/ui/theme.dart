// lib/ui/theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Themes {
  static final light = ThemeData(
    colorScheme: ColorScheme.light(background: Colors.white),
    primaryColor: Colors.blue,
  );

  static final dark = ThemeData(
    colorScheme: ColorScheme.dark(background: Colors.grey[900]!),
    primaryColor: Colors.blue,
  );
}

const Color primaryClr = Color(0xFF4e5ae8);
const Color pinkClr = Color(0xFFff4667);
const Color yellowClr = Color(0xFFe8b923);

TextStyle get headingStyle => GoogleFonts.lato(
  textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
);

TextStyle get subHeadingStyle => GoogleFonts.lato(
  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
);

TextStyle get titleStyle => GoogleFonts.lato(
  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
);

TextStyle get subTitleStyle => GoogleFonts.lato( // ← Doit être une fonction
  textStyle: const TextStyle(fontSize: 14, color: Colors.grey),
);