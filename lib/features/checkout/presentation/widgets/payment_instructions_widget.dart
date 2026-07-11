import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/payment_info.dart';

/// Shows transfer instructions for bank / MoMo payments. Renders nothing for
/// COD. The amount + order code are pre-filled so the buyer can pay manually.
///
/// NOTE: no real payment is processed — this is display-only demo info.
class PaymentInstructions extends StatelessWidget {
  final String paymentMethod;
  final int amount;
  final String orderCode;

  const PaymentInstructions({
    super.key,
    required this.paymentMethod,
    required this.amount,
    required this.orderCode,
  });

  @override
  Widget build(BuildContext context) {
    switch (paymentMethod) {
      case 'bank':
        return _buildCard(
          context,
          title: 'Hướng dẫn chuyển khoản',
          icon: Icons.account_balance_outlined,
          rows: [
            ('Ngân hàng', PaymentInfo.bankName),
            ('Số tài khoản', PaymentInfo.bankAccount),
            ('Chủ tài khoản', PaymentInfo.bankAccountHolder),
            ('Số tiền', formatVnd(amount)),
            ('Nội dung', orderCode),
          ],
          qr: Image.network(
            PaymentInfo.vietQrImageUrl(amount: amount, content: orderCode),
            height: 180,
            width: 180,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : const SizedBox(
                    height: 180,
                    width: 180,
                    child: Center(child: CircularProgressIndicator()),
                  ),
            errorBuilder: (context, error, stack) => const SizedBox(
              height: 180,
              width: 180,
              child: Center(child: Icon(Icons.qr_code_2, size: 64)),
            ),
          ),
        );
      case 'momo':
        return _buildCard(
          context,
          title: 'Thanh toán qua MoMo',
          icon: Icons.account_balance_wallet_outlined,
          rows: [
            ('Số điện thoại', PaymentInfo.momoPhone),
            ('Người nhận', PaymentInfo.momoAccountHolder),
            ('Số tiền', formatVnd(amount)),
            ('Nội dung', orderCode),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<(String, String)> rows,
    Widget? qr,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(
                      row.$1,
                      style: TextStyle(
                        color: context.palette.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    child: SelectableText(
                      row.$2,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (qr != null) ...[
            const SizedBox(height: 8),
            Center(child: qr),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'Quét mã QR bằng app ngân hàng để thanh toán',
                style: TextStyle(
                  fontSize: 12,
                  color: context.palette.textSecondary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            'Đơn sẽ được xử lý sau khi shop nhận được thanh toán.',
            style: TextStyle(
              fontSize: 12,
              color: context.palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
