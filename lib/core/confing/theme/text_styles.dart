import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:kakuro/core/confing/theme/app_colors.dart';

final class AppTextStyle {
  AppTextStyle._();

  static TextStyle headlineLarge = TextStyle(
    fontFamily: 'SfPro',
    fontSize: 80.sp,
    height: 0.8,
    fontWeight: FontWeight.w400,
    fontStyle: FontStyle.normal,
    letterSpacing: -0.06 * 80,
    color: AppColors.white,
  );

  static TextStyle headlineMedium = TextStyle(
    fontFamily: 'SfPro',
    fontWeight: FontWeight.w600,
    fontStyle: FontStyle.normal,
    fontSize: 16.sp,
    height: 0.8,
    letterSpacing: -0.06 * 16,
    color: AppColors.white,
  );

  static TextStyle headlineSmall = TextStyle(
    fontFamily: 'SfPro',
    fontWeight: FontWeight.w700,
    fontStyle: FontStyle.normal,
    fontSize: 14.sp,
    height: 24 / 14,
    letterSpacing: 0.02 * 14,
  );

  static TextStyle displayLarge = TextStyle(
    fontFamily: 'SfPro',
    fontWeight: FontWeight.w600,
    fontSize: 16.sp,
    fontStyle: FontStyle.normal,
    height: 24 / 16,
    letterSpacing: 0,
  );

  static TextStyle displayMedium = TextStyle(
    fontFamily: 'SfPro',
    fontSize: 24.sp,
    fontWeight: FontWeight.w500,
    fontStyle: FontStyle.normal,
    height: 1.0,
    letterSpacing: -0.04 * 24,
  );

  static TextStyle displaySmall = TextStyle(
    fontFamily: 'SfPro',
    fontWeight: FontWeight.w400,
    fontSize: 14.sp,
    fontStyle: FontStyle.normal,
    height: 1.0,
    letterSpacing: 0,
  );

  static TextStyle titleMedium = TextStyle(
    fontFamily: 'SfPro',
    fontWeight: FontWeight.w600,
    fontSize: 17.sp,
    height: 22 / 17,
    letterSpacing: -0.41,
  );

  static TextStyle titleSmall = TextStyle(
    fontFamily: 'SfPro',
    fontWeight: FontWeight.w400,
    fontSize: 13.sp,
    height: 18 / 13,
    letterSpacing: -0.08,
  );
}
