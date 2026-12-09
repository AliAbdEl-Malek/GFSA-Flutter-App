import 'package:flutter/material.dart';
import 'package:logix_app/Constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

ThemeData themeData = ThemeData();

ThemeData themeDataCutom(Color color,
    {Brightness brightness = Brightness.light}) {
  kColorsPrimary = color;
  final isDark = brightness == Brightness.dark;
  final surface = isDark ? const Color(0xFF1B2327) : kColorsBackground;
  final surfaceAlt = isDark ? const Color(0xFF121A1D) : kColorsDeepBackground;
  final textPrimary = isDark ? const Color(0xFFF4F8F7) : kColorsBlack;
  final textSecondary = isDark ? const Color(0xFFCFD7D5) : kColorsBlackLight;
  final textMuted = isDark ? const Color(0xFF9AA9A5) : kColorsBlackLight2;
  final borderColor = isDark ? const Color(0xFF314046) : kGfsaBorder;

  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: surfaceAlt,
    canvasColor: surfaceAlt,
    cardColor: surface,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: color,
      primary: color,
      secondary: kSecondaryColor,
      tertiary: kAccentColor,
      surface: surface,
      brightness: brightness,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: color,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      hintStyle: TextStyle(
        fontSize: 14.sp,
        color: textMuted,
        fontWeight: FontWeight.w500,
      ),
      labelStyle: TextStyle(
        fontSize: 14.sp,
        color: color,
        fontWeight: FontWeight.w700,
      ),
      errorStyle: TextStyle(
        fontSize: 12.sp,
        color: kColorsDanger,
        fontWeight: FontWeight.w600,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide(color: color, width: 1.3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: const BorderSide(color: kColorsDanger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: const BorderSide(color: kColorsDanger, width: 1.3),
      ),
    ),
    textTheme: TextTheme(
      headlineSmall: TextStyle(
        fontSize: 23.0.sp,
        fontWeight: FontWeight.w900,
        color: textPrimary,
      ),
      headlineMedium: TextStyle(
        fontSize: 21.sp,
        fontWeight: FontWeight.w900,
        color: textPrimary,
      ),
      displaySmall: TextStyle(
        fontSize: 21.0.sp,
        fontWeight: FontWeight.w800,
        color: color,
      ),
      displayLarge: TextStyle(
        fontSize: 29.0.sp,
        fontWeight: FontWeight.w900,
        color: textPrimary,
      ),
      displayMedium: TextStyle(
        fontSize: 21.0.sp,
        fontWeight: FontWeight.w800,
        color: textSecondary,
      ),
      titleLarge: TextStyle(
        fontSize: 24.0.sp,
        fontWeight: FontWeight.w900,
        color: textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 21.0.sp,
        fontWeight: FontWeight.w800,
        color: textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 19.0.sp,
        fontWeight: FontWeight.w900,
        color: textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 22.0.sp,
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(
        fontSize: 24.0.sp,
        color: textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodySmall: TextStyle(
        fontSize: 20.0.sp,
        color: textSecondary,
        fontWeight: FontWeight.w600,
      ),
      labelSmall: TextStyle(
        fontSize: 16.0.sp,
        fontWeight: FontWeight.w700,
      ),
    ),
    iconTheme: IconThemeData(
      color: color,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: kColorsBackground,
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 12.h),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
        textStyle: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w900,
          fontFamily: 'Cairo',
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: color,
        textStyle: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w700,
          fontFamily: 'Cairo',
        ),
      ),
    ),
    focusColor: kColorsPrimaryLight,
    hintColor: textMuted,
    primaryColor: color,
    fontFamily: 'Cairo',
    primarySwatch: buildMaterialColor(color),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? surface : color,
      foregroundColor: kColorsBackground,
      centerTitle: true,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}

MaterialColor buildMaterialColor(Color color) {
  List strengths = <double>[.05];
  Map<int, Color> swatch = {};
  final int r = color.red, g = color.green, b = color.blue;

  for (int i = 1; i < 10; i++) {
    strengths.add(0.1 * i);
  }
  strengths.forEach((strength) {
    final double ds = 0.5 - strength;
    swatch[(strength * 1000).round()] = Color.fromRGBO(
      r + ((ds < 0 ? r : (255 - r)) * ds).round(),
      g + ((ds < 0 ? g : (255 - g)) * ds).round(),
      b + ((ds < 0 ? b : (255 - b)) * ds).round(),
      1,
    );
  });
  return MaterialColor(color.value, swatch);
}
