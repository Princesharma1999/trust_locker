import 'package:flutter/material.dart';
import '../constants/app_dimen.dart';

/// Reusable white card with rounded corners and subtle shadow for forms/sections.
class RoundedContainerCard extends StatelessWidget {
  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  const RoundedContainerCard({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:const EdgeInsets.symmetric(vertical: 18),
      constraints: BoxConstraints(maxWidth: maxWidth ?? AppDimen.cardMaxWidth),
      padding: padding ??
          const EdgeInsets.symmetric(
            horizontal: AppDimen.cardHorizontalPadding,
            vertical: AppDimen.cardVerticalPadding,
          ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimen.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
