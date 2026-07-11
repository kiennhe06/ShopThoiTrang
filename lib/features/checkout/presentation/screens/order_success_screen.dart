import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/models/address_model.dart';
import '../widgets/payment_instructions_widget.dart';

/// Shown once after an order is placed successfully.
class OrderSuccessScreen extends StatelessWidget {
  final OrderResult? result;

  const OrderSuccessScreen({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 64,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Đặt hàng thành công!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Cảm ơn bạn đã mua sắm tại Shop Thời Trang.\nChúng tôi sẽ liên hệ xác nhận đơn sớm nhất.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 28),
              if (result != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.palette.inputFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _row('Mã đơn hàng', result!.code, bold: true),
                      const SizedBox(height: 8),
                      _row('Tạm tính', formatVnd(result!.subtotal)),
                      const SizedBox(height: 8),
                      _row(
                        'Phí vận chuyển',
                        result!.shippingFee == 0
                            ? 'Miễn phí'
                            : formatVnd(result!.shippingFee),
                      ),
                      const Divider(height: 20),
                      _row('Tổng cộng', formatVnd(result!.total), bold: true),
                    ],
                  ),
                ),
              if (result != null && result!.paymentMethod != 'cod') ...[
                const SizedBox(height: 16),
                PaymentInstructions(
                  paymentMethod: result!.paymentMethod,
                  amount: result!.total,
                  orderCode: result!.code,
                ),
              ],
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.orders),
                child: const Text('Xem đơn hàng của tôi'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go(AppRoutes.home),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Tiếp tục mua sắm'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
