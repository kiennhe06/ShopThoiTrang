import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../data/models/address_model.dart';
import '../providers/checkout_provider.dart';

/// Shipping fee rules — mirror the backend (display only; the server
/// recomputes the real total when the order is placed).
const int _shippingFee = 30000;
const int _freeShippingThreshold = 500000;

/// Order confirmation: address, payment method, items, totals, place order.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  bool _placing = false;

  AddressModel? _effectiveAddress(List<AddressModel> addresses) {
    final selected = ref.watch(selectedAddressProvider);
    if (selected != null) return selected;
    if (addresses.isEmpty) return null;
    return addresses.firstWhere(
      (a) => a.isDefault,
      orElse: () => addresses.first,
    );
  }

  Future<void> _placeOrder(AddressModel? address) async {
    if (address == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn địa chỉ giao hàng'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final ordered = ref.read(selectedCartItemsProvider);
    if (ordered.isEmpty) return;
    setState(() => _placing = true);
    try {
      final result = await ref
          .read(checkoutRepositoryProvider)
          .createOrder(
            addressId: address.id,
            paymentMethod: ref.read(paymentMethodProvider).value,
            items: ordered,
          );
      // Remove only the items that were actually ordered
      await ref
          .read(cartProvider.notifier)
          .removeKeys(ordered.map((e) => e.key).toSet());
      // New order should appear in the history list.
      ref.invalidate(ordersProvider);
      if (mounted) {
        context.go(AppRoutes.orderSuccess, extra: result);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _placing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(selectedCartItemsProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    final payment = ref.watch(paymentMethodProvider);
    final addressesAsync = ref.watch(addressesProvider);
    final shipping = subtotal >= _freeShippingThreshold ? 0 : _shippingFee;

    return Scaffold(
      appBar: AppBar(title: const Text('Xác nhận đơn hàng')),
      body: addressesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Có lỗi xảy ra: $e'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(addressesProvider),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
        data: (addresses) {
          final address = _effectiveAddress(addresses);
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _SectionCard(
                      icon: Icons.location_on_outlined,
                      title: 'Địa chỉ giao hàng',
                      onTap: () => context.push(AppRoutes.checkoutAddress),
                      child: address == null
                          ? const Text(
                              'Chưa có địa chỉ — bấm để thêm',
                              style: TextStyle(color: AppColors.textSecondary),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${address.fullName} · ${address.phone}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  address.fullAddress,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      icon: payment.icon,
                      title: 'Phương thức thanh toán',
                      onTap: () => context.push(AppRoutes.checkoutPayment),
                      child: Text(payment.label),
                    ),
                    const SizedBox(height: 12),
                    // Items summary
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.palette.inputFill),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sản phẩm (${items.length})',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          ...items.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.name} (${item.size}, ${item.color}) x${item.quantity}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    formatVnd(item.lineTotal),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(height: 20),
                          _totalRow('Tạm tính', formatVnd(subtotal)),
                          const SizedBox(height: 6),
                          _totalRow(
                            'Phí vận chuyển',
                            shipping == 0 ? 'Miễn phí' : formatVnd(shipping),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Tổng cộng',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                formatVnd(subtotal + shipping),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                decoration: BoxDecoration(
                  color: context.palette.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _placing ? null : () => _placeOrder(address),
                    child: _placing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text('Đặt hàng · ${formatVnd(subtotal + shipping)}'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _totalRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(value),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Widget child;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.palette.inputFill),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  child,
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
