import 'package:flutter/material.dart';

/// UI metadata for an order status value coming from the backend.
class OrderStatusInfo {
  final String label;
  final Color color;
  final IconData icon;

  const OrderStatusInfo(this.label, this.color, this.icon);
}

/// Maps a raw backend status string to a Vietnamese label + color + icon.
OrderStatusInfo orderStatusInfo(String status) {
  switch (status) {
    case 'confirmed':
      return const OrderStatusInfo(
        'Đã xác nhận',
        Colors.blue,
        Icons.verified_outlined,
      );
    case 'shipping':
      return const OrderStatusInfo(
        'Đang giao',
        Colors.indigo,
        Icons.local_shipping_outlined,
      );
    case 'delivered':
      return const OrderStatusInfo(
        'Đã giao',
        Colors.green,
        Icons.check_circle_outline,
      );
    case 'cancelled':
      return const OrderStatusInfo(
        'Đã hủy',
        Colors.redAccent,
        Icons.cancel_outlined,
      );
    case 'pending':
    default:
      return const OrderStatusInfo(
        'Chờ xác nhận',
        Colors.orange,
        Icons.hourglass_top_outlined,
      );
  }
}

/// Human label for a payment method value (`cod` | `bank` | `momo`).
String paymentMethodLabel(String method) {
  switch (method) {
    case 'bank':
      return 'Chuyển khoản ngân hàng';
    case 'momo':
      return 'Ví MoMo';
    case 'cod':
    default:
      return 'Thanh toán khi nhận hàng (COD)';
  }
}
