import 'package:flutter/material.dart';
import 'package:field_ops/src/core/theme/app_colors.dart';
import 'package:field_ops/src/core/theme/app_typography.dart';
import 'package:field_ops/src/core/theme/app_dimensions.dart';
import 'package:field_ops/src/core/theme/app_shadows.dart';

class FormHeader extends StatelessWidget {
  final VoidCallback onBack;

  const FormHeader({
    super.key,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.lg,
        vertical: AppDimensions.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
        boxShadow: [AppShadows.sm],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          ),
          const SizedBox(width: AppDimensions.sm),
          const Text(
            'Nueva Inspección',
            style: AppTypography.h2,
          ),
        ],
      ),
    );
  }
}
