import 'package:flutter/material.dart';

/// App-wide color constants (use with Color(0xffRRGGBB) or Color(AppColors.xxx))
class AppColors {
  static const primaryDeepBlue = 0xff1A3E72;
  static const secondaryRoyalBlue = 0xff3F6AE0;
  static const linkBlue = 0xff347AE2;
  static const backgroundLightGrey = 0xffF8F9FA;
  static const textPrimaryDark = 0xff334155;
  static const textSecondaryGrey = 0xff64748B;
  static const textLightGrey = 0xff94A3B8;
  static const iconCircleLightBlue = 0xffE6EDF5;
  static const borderLightGrey = 0xffE5E7EB;

  static Color get primary => Color(primaryDeepBlue);
  static Color get link => Color(linkBlue);
  static Color get background => Color(backgroundLightGrey);
  static Color get textPrimary => Color(textPrimaryDark);
  static Color get textSecondary => Color(textSecondaryGrey);
  static Color get textLight => Color(textLightGrey);
  static Color get iconCircle => Color(iconCircleLightBlue);
  static Color get border => Color(borderLightGrey);
}