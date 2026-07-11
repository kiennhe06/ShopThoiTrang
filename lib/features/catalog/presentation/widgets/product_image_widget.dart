import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Network product image with loading shimmer and offline fallback icon.
class ProductImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const ProductImage({super.key, required this.url, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: context.palette.inputFill,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: context.palette.inputFill,
          child: const Icon(
            Icons.image_not_supported_outlined,
            size: 40,
            color: AppColors.textSecondary,
          ),
        );
      },
    );
  }
}
