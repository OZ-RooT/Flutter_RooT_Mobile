import 'package:flutter/material.dart';

class ThemeColors {
  final Color white;
  final Color black;
  final Color lightGreen;
  final Color lightPink;
  final Color lightBlue;
  final Color lightOrange;
  final Color lightYellow;

  ThemeColors({
    required this.white,
    required this.black,
    required this.lightGreen,
    required this.lightPink,
    required this.lightBlue,
    required this.lightOrange,
    required this.lightYellow,
  });

  static ThemeColors of(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return ThemeColors(
      white: isDarkMode ? const Color(0xffFFFFFF) : const Color(0xffFFFFFF),
      black: isDarkMode ? const Color(0xff000000) : const Color(0xff000000),
      lightGreen: isDarkMode ? const Color(0xff7FFB5E) : const Color(0xff7FFB5E),
      lightPink: isDarkMode ? const Color(0xffF676FF) : const Color(0xffF676FF),
      lightBlue: isDarkMode ? const Color(0xff18C9FF) : const Color(0xff18C9FF),
      lightOrange: isDarkMode ? const Color(0xffFF5B32) : const Color(0xffFF5B32),
      lightYellow: isDarkMode ? const Color(0xffFBEA38) : const Color(0xffFFD93D),
    );
  }
}