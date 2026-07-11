import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/favorite_provider.dart';

/// Heart toggle for a product. Prompts login when the user is a guest.
class FavoriteButton extends ConsumerWidget {
  final String productId;
  final double size;

  /// Wrap the icon in a translucent circle (for use over product images).
  final bool filledBackground;

  const FavoriteButton({
    super.key,
    required this.productId,
    this.size = 22,
    this.filledBackground = false,
  });

  Future<void> _onTap(BuildContext context, WidgetRef ref) async {
    if (!ref.read(authRepositoryProvider).isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để dùng yêu thích')),
      );
      context.push('/login');
      return;
    }
    try {
      await ref.read(favoriteIdsProvider.notifier).toggle(productId);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(
      favoriteIdsProvider.select(
        (s) => s.valueOrNull?.contains(productId) ?? false,
      ),
    );

    final icon = Icon(
      isFav ? Icons.favorite : Icons.favorite_border,
      size: size,
      color: isFav
          ? AppColors.error
          : (filledBackground ? Colors.white : AppColors.textSecondary),
    );

    return InkResponse(
      onTap: () => _onTap(context, ref),
      radius: size,
      child: filledBackground
          ? Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.28),
                shape: BoxShape.circle,
              ),
              child: icon,
            )
          : Padding(padding: const EdgeInsets.all(4), child: icon),
    );
  }
}
