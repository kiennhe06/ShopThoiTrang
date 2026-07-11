import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../favorites/presentation/providers/favorite_provider.dart';

/// The "Tài khoản" tab: profile header + menu (orders, addresses, theme,
/// logout).
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _ProfileHeader(
            userAsync: userAsync,
            onRetry: () => ref.invalidate(currentUserProvider),
          ),
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.receipt_long_outlined,
            title: 'Đơn hàng của tôi',
            subtitle: 'Theo dõi và xem lại các đơn đã đặt',
            onTap: () => context.push(AppRoutes.orders),
          ),
          _MenuTile(
            icon: Icons.favorite_border,
            title: 'Sản phẩm yêu thích',
            subtitle: 'Xem lại những sản phẩm đã lưu',
            onTap: () => context.push(AppRoutes.accountFavorites),
          ),
          _MenuTile(
            icon: Icons.location_on_outlined,
            title: 'Địa chỉ giao hàng',
            subtitle: 'Quản lý địa chỉ nhận hàng',
            onTap: () => context.push(AppRoutes.accountAddresses),
          ),
          _ThemeTile(),
          const SizedBox(height: 8),
          _MenuTile(
            icon: Icons.logout,
            title: 'Đăng xuất',
            danger: true,
            onTap: () => _confirmLogout(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất?'),
        content: const Text('Bạn sẽ cần đăng nhập lại để tiếp tục mua sắm.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(authRepositoryProvider).logout();
    ref.invalidate(currentUserProvider);
    ref.invalidate(favoriteIdsProvider);
    if (context.mounted) context.go(AppRoutes.login);
  }
}

class _ProfileHeader extends StatelessWidget {
  final AsyncValue userAsync;
  final VoidCallback onRetry;

  const _ProfileHeader({required this.userAsync, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.inputFill),
      ),
      child: userAsync.when(
        loading: () => const SizedBox(
          height: 56,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Row(
          children: [
            const Expanded(child: Text('Không tải được thông tin tài khoản')),
            TextButton(onPressed: onRetry, child: const Text('Thử lại')),
          ],
        ),
        data: (user) => Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.accent,
              child: Text(
                user.initial,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: context.palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    user.email,
                    style: TextStyle(
                      fontSize: 13,
                      color: context.palette.textSecondary,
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

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool danger;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.error : context.palette.textPrimary;
    return ListTile(
      leading: Icon(icon, color: danger ? AppColors.error : AppColors.accent),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w600, color: color),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: TextStyle(
                color: context.palette.textSecondary,
                fontSize: 12,
              ),
            ),
      trailing: danger
          ? null
          : Icon(Icons.chevron_right, color: context.palette.textSecondary),
      onTap: onTap,
    );
  }
}

/// Lets the user switch between System / Light / Dark themes.
class _ThemeTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    return ListTile(
      leading: const Icon(Icons.brightness_6_outlined, color: AppColors.accent),
      title: Text(
        'Giao diện',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: context.palette.textPrimary,
        ),
      ),
      subtitle: Text(
        _label(mode),
        style: TextStyle(color: context.palette.textSecondary, fontSize: 12),
      ),
      trailing: Icon(Icons.chevron_right, color: context.palette.textSecondary),
      onTap: () => _openPicker(context, ref, mode),
    );
  }

  static String _label(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'Sáng',
    ThemeMode.dark => 'Tối',
    ThemeMode.system => 'Theo hệ thống',
  };

  void _openPicker(BuildContext context, WidgetRef ref, ThemeMode current) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeMode.values.map((mode) {
            final isSelected = mode == current;
            return ListTile(
              title: Text(_label(mode)),
              trailing: isSelected
                  ? const Icon(Icons.check, color: AppColors.accent)
                  : null,
              onTap: () {
                ref.read(themeModeProvider.notifier).setMode(mode);
                Navigator.pop(sheetContext);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
