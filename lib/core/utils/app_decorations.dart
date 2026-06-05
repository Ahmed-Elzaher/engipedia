import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_colors.dart';

/// Centralized decoration definitions to optimize performance
/// by reusing BoxDecoration and BoxShadow instances
abstract class AppDecorations {
  // Glass card shadow
  static const List<BoxShadow> glassCardShadow = [
    BoxShadow(
      color: Color(0x40000000),
      offset: Offset(0, 25),
      blurRadius: 50,
      spreadRadius: -12,
    ),
    BoxShadow(
      color: Color(0x121F2687),
      offset: Offset(0, 8),
      blurRadius: 32,
    ),
    BoxShadow(
      color: Color(0x40000000),
      offset: Offset(0, 4),
      blurRadius: 4,
    ),
  ];

  // Course progress card shadow
  static const List<BoxShadow> courseCardShadow = [
    BoxShadow(
      color: AppColors.black,
      offset: Offset(0, 4),
      blurRadius: 4,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x121F2687),
      offset: Offset(0, 8),
      blurRadius: 32,
    ),
  ];

  // White gradient for glass effect
  static const LinearGradient whiteGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.white, AppColors.primary200],
  );

  // Light gradient for glass inner
  static const LinearGradient lightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.white, AppColors.primary50],
  );

  // Input field gradient
  static const LinearGradient inputGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.primary400, AppColors.primary950],
  );

  // Error input gradient
  static LinearGradient errorInputGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.red, Colors.red.shade900],
  );

  // Common border radius
  static BorderRadius glassCardRadius() => BorderRadius.circular(8.r);
  static BorderRadius inputFieldRadius() => BorderRadius.circular(12.r);
  static BorderRadius smallRadius() => BorderRadius.circular(16.r);
}
