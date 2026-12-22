import 'package:flutter/material.dart';

import 'package:flipside/features/onboarding/data/stories.dart';

ThemeData appTheme() {
  const scheme = ColorScheme.light(
    primary: ink,
    onPrimary: Colors.white,
    onSurface: ink,
    error: Color(0xFFC4273F),
  );
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: width),
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'HankenGrotesk',
    scaffoldBackgroundColor: Colors.white,
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      enabledBorder: border(const Color(0xFFB9B6C6), 1.2),
      focusedBorder: border(ink, 1.6),
      errorBorder: border(scheme.error, 1.2),
      focusedErrorBorder: border(scheme.error, 1.6),
    ),
  );
}
