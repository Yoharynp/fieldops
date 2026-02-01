import 'package:flutter/material.dart';
import 'package:field_ops/src/core/theme/app_colors.dart';
import 'package:field_ops/src/core/theme/app_typography.dart';
import 'package:field_ops/src/core/theme/app_dimensions.dart';
import 'dart:io';

class PhotoSection extends StatelessWidget {
  final List<String> photos;
  final VoidCallback onAddPhoto;
  final Function(int) onRemovePhoto;

  const PhotoSection({
    super.key,
    required this.photos,
    required this.onAddPhoto,
    required this.onRemovePhoto,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Evidencia Fotográfica', style: AppTypography.labelLarge),
            const SizedBox(width: 8),
            Text(
              '(Máximo 3 fotos)',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.md),

        Row(
          children: [

            ...photos.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(right: AppDimensions.md),
                child: PhotoThumbnail(
                  index: entry.key,
                  imagePath: entry.value,
                  onRemove: () => onRemovePhoto(entry.key),
                ),
              );
            }),


            if (photos.length < 3)
              AddPhotoButton(onTap: onAddPhoto),
          ],
        ),
      ],
    );
  }
}

class PhotoThumbnail extends StatelessWidget {
  final int index;
  final String imagePath;
  final VoidCallback onRemove;

  const PhotoThumbnail({
    super.key,
    required this.index,
    required this.imagePath,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(color: AppColors.inputBorder),
            image: DecorationImage(
                image: FileImage(File(imagePath)),
                fit: BoxFit.cover,
            )
          ),
        ),


        Positioned(
          top: 8,
          right: 8,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class AddPhotoButton extends StatelessWidget {
  final VoidCallback onTap;

  const AddPhotoButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(
            color: AppColors.inputBorder,
            width: 2,
            style: BorderStyle.solid,
          ),
        ),


        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.camera_alt,
              size: 32,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 8),
            Text(
              'Agregar',
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
