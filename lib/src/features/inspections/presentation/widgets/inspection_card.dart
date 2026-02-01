import 'package:flutter/material.dart';
import 'package:field_ops/src/core/database/app_database.dart';

import 'package:field_ops/src/core/theme/app_colors.dart';
import 'package:field_ops/src/core/theme/app_typography.dart';
import 'package:field_ops/src/core/theme/app_dimensions.dart';
import 'package:field_ops/src/core/theme/status_config.dart';
import 'package:intl/intl.dart';

class InspectionCard extends StatelessWidget {
  final Inspection inspection;
  final VoidCallback? onTap;

  const InspectionCard({super.key, 
    required this.inspection,
    this.onTap,
  });

  StatusConfig _getSyncStatusConfig() {
    final syncStatus = SyncStatus.fromInt(inspection.syncStatus);
    
    switch (syncStatus) {
      case SyncStatus.synced:
        return const StatusConfig(
          icon: Icons.check_circle,
          text: 'Sincronizado',
          bgColor: AppColors.successLight,
          textColor: AppColors.successText,
          iconColor: AppColors.success,
        );
      case SyncStatus.pendingInsert:
      case SyncStatus.pendingUpdate:
        return const StatusConfig(
          icon: Icons.upload,
          text: 'Pendiente',
          bgColor: AppColors.warningLight,
          textColor: AppColors.warningText,
          iconColor: AppColors.warning,
        );
      case SyncStatus.error:
        return const StatusConfig(
          icon: Icons.error,
          text: 'Error',
          bgColor: AppColors.errorLight,
          textColor: AppColors.errorText,
          iconColor: AppColors.error,
        );
    }
  }


  IconData _getEquipmentIcon() {
    return Icons.bolt;
  }

  @override
  Widget build(BuildContext context) {
    final statusConfig = _getSyncStatusConfig();
    final dateFormat = DateFormat('dd/MM HH:mm');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [

            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
              child: Icon(
                _getEquipmentIcon(),
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppDimensions.lg),


            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    inspection.title,
                    style: AppTypography.labelLarge.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${inspection.location} • ${dateFormat.format(inspection.createdAt)}',
                    style: AppTypography.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),


            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.md,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: statusConfig.bgColor,
                borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    statusConfig.icon,
                    size: 16,
                    color: statusConfig.iconColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    statusConfig.text,
                    style: AppTypography.labelSmall.copyWith(
                      color: statusConfig.textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
