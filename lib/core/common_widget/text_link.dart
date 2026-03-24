import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Clickable link text (e.g. Forgot Password, Create Account, footer links).
class TextLink extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? textColor;

  const TextLink({
    super.key,
    required this.text,
    this.onPressed,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          color: textColor ?? AppColors.link,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
