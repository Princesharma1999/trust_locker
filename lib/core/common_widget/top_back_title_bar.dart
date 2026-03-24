import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Simple top row with back button and centered title (used on auth screens).
class TopBackTitleBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  const TopBackTitleBar({
    super.key,
    required this.title,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          color: AppColors.textPrimary,
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 44), // keeps title centered
      ],
    );
  }
}
