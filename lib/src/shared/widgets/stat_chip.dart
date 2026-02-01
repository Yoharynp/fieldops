import 'package:flutter/material.dart';
import 'package:field_ops/src/core/theme/app_typography.dart';
import 'package:field_ops/src/core/theme/app_dimensions.dart';

class StatChip extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final Color bgColor;
  final Color? textColor;

  const StatChip({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.bgColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.md,
        vertical: AppDimensions.sm,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: AppDimensions.sm),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: textColor ?? iconColor,

            ),
          ),
        ],
      ),
    );
  }
}
