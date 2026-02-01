import 'package:flutter/material.dart';
import 'package:field_ops/src/core/theme/app_colors.dart';
import 'package:field_ops/src/core/theme/app_typography.dart';
import 'package:field_ops/src/core/theme/app_dimensions.dart';
import 'package:field_ops/src/core/theme/app_shadows.dart';
import 'package:field_ops/src/shared/widgets/stat_chip.dart';

class DashboardHeader extends StatelessWidget {
  final bool isOffline;
  final int syncedCount;
  final int pendingCount;

  const DashboardHeader({
    super.key,
    required this.isOffline,
    required this.syncedCount,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.xxl),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
        boxShadow: [AppShadows.sm],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text('Field Ops', style: AppTypography.h1),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Almacén Norte',
                        style: AppTypography.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),


              _ConnectionBadge(isOffline: isOffline),
            ],
          ),

          const SizedBox(height: AppDimensions.lg),


          Row(
            children: [
              StatChip(
                icon: Icons.check_circle,
                iconColor: AppColors.success,
                label: '$syncedCount Sincronizados',
                bgColor: AppColors.successLight,
                textColor: AppColors.successText,
              ),
              if (pendingCount > 0) ...[
                const SizedBox(width: AppDimensions.md),
                StatChip(
                  icon: Icons.upload,
                  iconColor: AppColors.warning,
                  label: '$pendingCount Pendientes',
                  bgColor: AppColors.warningLight,
                  textColor: AppColors.warningText,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ConnectionBadge extends StatelessWidget {
  final bool isOffline;

  const _ConnectionBadge({required this.isOffline});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.md,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: isOffline ? AppColors.background : AppColors.successLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(
          color: isOffline ? AppColors.border : AppColors.success,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isOffline ? AppColors.textTertiary : AppColors.success,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isOffline ? 'Offline' : 'Online',
            style: AppTypography.labelSmall.copyWith(
              color: isOffline ? AppColors.textSecondary : AppColors.successText,
            ),
          ),
        ],
      ),
    );
  }
}
