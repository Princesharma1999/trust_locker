import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimen.dart';

/// Outlined button for social sign-in (Google, Apple, etc.) with logo and label.
class SocialSignInButton extends StatelessWidget {
  final Widget icon;
  final String label;
  final VoidCallback? onPressed;

  const SocialSignInButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        side: BorderSide(color: AppColors.border),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimen.buttonRadius),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: 24, height: 24, child: icon),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

/// Predefined Google icon (simple "G" placeholder; replace with asset if needed).
Widget get googleIcon => const Text(
  'G',
  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
);

/// Apple logo from CupertinoIcons.
Widget get appleIcon => Icon(Icons.apple, size: 22, color: AppColors.textPrimary);