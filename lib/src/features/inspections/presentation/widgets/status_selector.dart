import 'package:flutter/material.dart';
import 'package:field_ops/src/core/theme/app_colors.dart';
import 'package:field_ops/src/core/theme/app_typography.dart';
import 'package:field_ops/src/core/theme/app_dimensions.dart';
import 'package:field_ops/src/core/utils/equipment_status.dart';

class StatusSelector extends StatelessWidget {
  final EquipmentStatus selectedStatus;
  final Function(EquipmentStatus) onStatusChanged;

  const StatusSelector({
    super.key,
    required this.selectedStatus,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Estado del Equipo',
          style: AppTypography.labelLarge,
        ),
        const SizedBox(height: AppDimensions.md),

        ...EquipmentStatus.values.map((status) {
          final isSelected = selectedStatus == status;
          final config = _getStatusConfig(status);

          return Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.md),
            child: GestureDetector(
              onTap: () => onStatusChanged(status),
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.md),
                decoration: BoxDecoration(
                  color: isSelected ? config.bgColor : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  border: Border.all(
                    color: isSelected ? config.borderColor : AppColors.border,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [

                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? config.color : AppColors.inputBorder,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? Center(
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: config.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: AppDimensions.md),
                    Text(
                      config.label,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.w500,
                        color: isSelected ? config.color : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  _StatusOptionConfig _getStatusConfig(EquipmentStatus status) {
    switch (status) {
      case EquipmentStatus.operativo:
        return _StatusOptionConfig(
          label: 'Operativo',
          color: AppColors.success,
          bgColor: AppColors.successLight,
          borderColor: AppColors.success,
        );
      case EquipmentStatus.mantenimiento:
        return _StatusOptionConfig(
          label: 'Requiere Mantenimiento',
          color: AppColors.warning,
          bgColor: AppColors.warningLight,
          borderColor: AppColors.warning,
        );
      case EquipmentStatus.critico:
        return _StatusOptionConfig(
          label: 'Crítico',
          color: AppColors.error,
          bgColor: AppColors.errorLight,
          borderColor: AppColors.error,
        );
    }
  }
}

class _StatusOptionConfig {
  final String label;
  final Color color;
  final Color bgColor;
  final Color borderColor;

  _StatusOptionConfig({
    required this.label,
    required this.color,
    required this.bgColor,
    required this.borderColor,
  });
}
