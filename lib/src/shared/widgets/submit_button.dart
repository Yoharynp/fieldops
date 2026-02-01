import 'package:flutter/material.dart';
import 'package:field_ops/src/core/theme/app_colors.dart';
import 'package:field_ops/src/core/theme/app_typography.dart';
import 'package:field_ops/src/core/theme/app_dimensions.dart';
import 'package:field_ops/src/core/theme/app_shadows.dart';

class SubmitButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;

  const SubmitButton({
    super.key,
    required this.onPressed,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.xxl),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [AppShadows.lg],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.inputBorder,
            disabledForegroundColor: AppColors.textSecondary,
            elevation: isEnabled ? 8 : 0,
            shadowColor: AppColors.primary.withValues(alpha: 0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
          ),
          child: Text(
            label,
            style: AppTypography.button,
          ),
        ),
      ),
    );
  }
}
