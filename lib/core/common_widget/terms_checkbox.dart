import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Checkbox row for accepting Terms/Privacy with optional inline error.
class TermsCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?>? onChanged;
  final bool showError;
  final VoidCallback? onTermsTap;
  final VoidCallback? onPrivacyTap;

  const TermsCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.showError = false,
    this.onTermsTap,
    this.onPrivacyTap,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(fontSize: 12, color: AppColors.textPrimary, height: 1.3);
    final linkStyle = TextStyle(fontSize: 12, color: AppColors.textPrimary, fontWeight: FontWeight.w600);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: Checkbox(
                value: value,
                onChanged: onChanged,
                activeColor: AppColors.primary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Wrap(
                  children: [
                    Text('I agree to the ', style: textStyle),
                    GestureDetector(
                      onTap: onTermsTap,
                      child: Text('Terms of Service', style: linkStyle),
                    ),
                    Text(' and ', style: textStyle),
                    GestureDetector(
                      onTap: onPrivacyTap,
                      child: Text('Privacy Policy', style: linkStyle),
                    ),
                    Text(', including how TrustLocker secures my data.', style: textStyle),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (showError) ...[
          const SizedBox(height: 6),
          Text(
            'You must accept the Terms & Privacy Policy',
            style: const TextStyle(fontSize: 12, color: Colors.redAccent),
          ),
        ],
      ],
    );
  }
}
