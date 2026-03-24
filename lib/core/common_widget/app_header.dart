import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimen.dart';

/// Branded header with icon, app name and optional tagline (e.g. login/signup).
class AppHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? tagline;

  const AppHeader({
    super.key,
    required this.icon,
    required this.title,
    this.tagline,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: AppDimen.iconCircleSize,
          height: AppDimen.iconCircleSize,
          decoration: BoxDecoration(
            color: AppColors.iconCircle,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 32, color: AppColors.primary),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        if (tagline != null) ...[
          const SizedBox(height: 4),
          Text(
            tagline!,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
