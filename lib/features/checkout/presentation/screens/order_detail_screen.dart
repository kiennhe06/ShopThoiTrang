import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../catalog/presentation/widgets/product_image_widget.dart';
import '../../../catalog/presentation/widgets/review_sheet_widget.dart';
import '../../data/models/order_model.dart';
import '../../data/order_display.dart';
import '../providers/checkout_provider.dart';
import '../widgets/payment_instructions_widget.dart';

/// Ordered steps of a normal order lifecycle (excludes the cancelled state).
const List<({String status, String label, IconData icon})> _timelineSteps = [
  (status: 'pending', label: 'Đã đặt', icon: Icons.receipt_long_outlined),
  (status: 'confirmed', label: 'Xác nhận', icon: Icons.verified_outlined),
  (status: 'shipping', label: 'Đang giao', icon: Icons.local_shipping_outlined),
  (status: 'delivered', label: 'Đã giao', icon: Icons.check_circle_outline),
];

/// Full detail of a single order: timeline, items, address, payment, totals.
class OrderDetailScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đơn hàng')),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Có lỗi xảy ra: $e'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(orderDetailProvider(orderId)),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
        data: (order) => _OrderDetailBody(order: order),
      ),
    );
  }
}

class _OrderDetailBody extends ConsumerStatefulWidget {
  final OrderModel order;

  const _OrderDetailBody({required this.order});

  @override
  ConsumerState<_OrderDetailBody> createState() => _OrderDetailBodyState();
}

class _OrderDetailBodyState extends ConsumerState<_OrderDetailBody> {
  bool _cancelling = false;
  Timer? _pollTimer;
  // Products reviewed during this session (to flip the button to "Đã đánh giá")
  final Set<String> _reviewedProductIds = {};

  Future<void> _reviewItem(OrderItemModel item) async {
    if (item.productId.isEmpty) return;
    final done = await showReviewSheet(context, item.productId);
    if (done == true && mounted) {
      setState(() => _reviewedProductIds.add(item.productId));
    }
  }

  @override
  void initState() {
    super.initState();
    // Auto-refresh the order every 12s so admin status changes appear live.
    // Uses skipLoadingOnRefresh (default) so the screen never flashes a spinner.
    _pollTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (!mounted) return;
      final status = widget.order.status;
      // Stop polling once the order reaches a final state
      if (status == 'delivered' || status == 'cancelled') {
        _pollTimer?.cancel();
        return;
      }
      ref.invalidate(orderDetailProvider(widget.order.id));
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _cancelOrder() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hủy đơn hàng?'),
        content: const Text(
          'Đơn hàng sẽ được hủy và số lượng sản phẩm được hoàn lại kho. '
          'Bạn có chắc chắn?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Không'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hủy đơn'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _cancelling = true);
    try {
      await ref.read(checkoutRepositoryProvider).cancelOrder(widget.order.id);
      ref.invalidate(orderDetailProvider(widget.order.id));
      ref.invalidate(ordersProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã hủy đơn hàng'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _cancelling = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final address = order.shippingAddress;
    final isCancelled = order.status == 'cancelled';

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(orderDetailProvider(order.id));
              await ref.read(orderDetailProvider(order.id).future);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Card(
                  child: isCancelled
                      ? _CancelledBanner()
                      : _StatusTimeline(status: order.status),
                ),
                const SizedBox(height: 12),
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _cardTitle(
                        context,
                        Icons.location_on_outlined,
                        'Địa chỉ nhận hàng',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${address.fullName} · ${address.phone}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        address.fullAddress,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: context.palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _cardTitle(
                        context,
                        Icons.shopping_bag_outlined,
                        'Sản phẩm',
                      ),
                      const SizedBox(height: 8),
                      ...order.items.map(
                        (item) => _OrderItemRow(
                          item: item,
                          canReview: order.status == 'delivered',
                          reviewed: _reviewedProductIds.contains(
                            item.productId,
                          ),
                          onReview: () => _reviewItem(item),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Card(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.payment_outlined,
                        color: AppColors.accent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Thanh toán',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          paymentMethodLabel(order.paymentMethod),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: context.palette.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Transfer instructions while the order is still pending
                if (order.status == 'pending') ...[
                  const SizedBox(height: 12),
                  PaymentInstructions(
                    paymentMethod: order.paymentMethod,
                    amount: order.total,
                    orderCode: order.code,
                  ),
                ],
                const SizedBox(height: 12),
                _Card(
                  child: Column(
                    children: [
                      _totalRow(context, 'Tạm tính', formatVnd(order.subtotal)),
                      const SizedBox(height: 6),
                      _totalRow(
                        context,
                        'Phí vận chuyển',
                        order.shippingFee == 0
                            ? 'Miễn phí'
                            : formatVnd(order.shippingFee),
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tổng cộng',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            formatVnd(order.total),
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
        ),
        // Cancel action — only for orders still awaiting confirmation
        if (order.status == 'pending')
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _cancelling ? null : _cancelOrder,
                  icon: _cancelling
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cancel_outlined),
                  label: const Text('Hủy đơn hàng'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _cardTitle(BuildContext context, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.accent, size: 20),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _totalRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: context.palette.textSecondary)),
        Text(value),
      ],
    );
  }
}

/// Horizontal 4-step progress indicator for a normal order.
class _StatusTimeline extends StatelessWidget {
  final String status;

  const _StatusTimeline({required this.status});

  @override
  Widget build(BuildContext context) {
    final currentIndex = _timelineSteps
        .indexWhere((s) => s.status == status)
        .clamp(0, 3);
    return Row(
      children: [
        for (var i = 0; i < _timelineSteps.length; i++) ...[
          _StepNode(
            step: _timelineSteps[i],
            done: i <= currentIndex,
            active: i == currentIndex,
          ),
          if (i < _timelineSteps.length - 1)
            Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.only(bottom: 22),
                color: i < currentIndex
                    ? AppColors.accent
                    : context.palette.inputFill,
              ),
            ),
        ],
      ],
    );
  }
}

class _StepNode extends StatelessWidget {
  final ({String status, String label, IconData icon}) step;
  final bool done;
  final bool active;

  const _StepNode({
    required this.step,
    required this.done,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.accent : context.palette.textSecondary;
    return Column(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: done ? AppColors.accent : context.palette.inputFill,
            shape: BoxShape.circle,
            border: active
                ? Border.all(
                    color: AppColors.accent.withValues(alpha: 0.35),
                    width: 3,
                  )
                : null,
          ),
          child: Icon(
            step.icon,
            size: 17,
            color: done ? Colors.white : context.palette.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 56,
          child: Text(
            step.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}

class _CancelledBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.cancel_outlined, color: AppColors.error),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Đơn hàng đã hủy',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Số lượng sản phẩm đã được hoàn lại kho.',
                style: TextStyle(
                  fontSize: 12,
                  color: context.palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  final OrderItemModel item;
  final bool canReview;
  final bool reviewed;
  final VoidCallback onReview;

  const _OrderItemRow({
    required this.item,
    required this.onReview,
    this.canReview = false,
    this.reviewed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 52,
              height: 52,
              child: ProductImage(url: item.imageUrl),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.size}, ${item.color} · x${item.quantity}',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.palette.textSecondary,
                  ),
                ),
                // Reviewing is only offered once the order is delivered
                if (canReview) ...[
                  const SizedBox(height: 6),
                  if (reviewed)
                    Row(
                      children: const [
                        Icon(
                          Icons.check_circle,
                          size: 14,
                          color: AppColors.success,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Đã đánh giá',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: onReview,
                      icon: const Icon(Icons.rate_review_outlined, size: 15),
                      label: const Text('Đánh giá'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: const BorderSide(color: AppColors.accent),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: const TextStyle(fontSize: 12),
                      ),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatVnd(item.lineTotal),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.palette.inputFill),
      ),
      child: child,
    );
  }
}
