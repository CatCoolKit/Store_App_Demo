import 'package:flutter/material.dart';
import 'package:store_app_demo/src/core/constants/app_colors.dart';
class AddProductImagesSection extends StatelessWidget {
  const AddProductImagesSection({
    super.key,
    required this.onPickGallery,
    required this.onTakePhoto,
  });

  final VoidCallback onPickGallery;
  final VoidCallback onTakePhoto;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        );

    ButtonStyle chipStyle() {
      return OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Ảnh sản phẩm', style: labelStyle),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              style: chipStyle(),
              onPressed: onPickGallery,
              icon: const Icon(Icons.image_outlined),
              label: const Text('Chọn ảnh'),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              style: chipStyle(),
              onPressed: onTakePhoto,
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Chụp ảnh'),
            ),
          ],
        ),
      ],
    );
  }
}
