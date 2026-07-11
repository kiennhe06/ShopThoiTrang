import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../data/models/address_model.dart';
import '../../data/models/order_model.dart';
import '../../data/repositories/checkout_repository.dart';

final checkoutRepositoryProvider = Provider<CheckoutRepository>((ref) {
  return CheckoutRepository(ref.read(dioProvider));
});

final addressesProvider = FutureProvider<List<AddressModel>>((ref) {
  return ref.read(checkoutRepositoryProvider).getAddresses();
});

/// The logged-in user's order history (most recent first).
/// autoDispose so it refetches every time the screen is opened — this way
/// status changes made by the admin appear without needing a manual refresh.
final ordersProvider = FutureProvider.autoDispose<List<OrderModel>>((ref) {
  return ref.read(checkoutRepositoryProvider).getOrders();
});

/// A single order by id, for the order-detail screen (refetched on reopen).
final orderDetailProvider = FutureProvider.autoDispose
    .family<OrderModel, String>((ref, id) {
      return ref.read(checkoutRepositoryProvider).getOrderById(id);
    });

/// Address picked for this checkout; falls back to the default one.
final selectedAddressProvider =
    NotifierProvider<SelectedAddressNotifier, AddressModel?>(
      SelectedAddressNotifier.new,
    );

class SelectedAddressNotifier extends Notifier<AddressModel?> {
  @override
  AddressModel? build() => null;

  void select(AddressModel address) => state = address;
}

/// Payment methods offered at checkout (bank/momo are mock for now).
enum PaymentMethod {
  cod('cod', 'Thanh toán khi nhận hàng (COD)', Icons.local_shipping_outlined),
  bank('bank', 'Chuyển khoản ngân hàng', Icons.account_balance_outlined),
  momo('momo', 'Ví MoMo', Icons.account_balance_wallet_outlined);

  final String value;
  final String label;
  final IconData icon;
  const PaymentMethod(this.value, this.label, this.icon);
}

final paymentMethodProvider =
    NotifierProvider<PaymentMethodNotifier, PaymentMethod>(
      PaymentMethodNotifier.new,
    );

class PaymentMethodNotifier extends Notifier<PaymentMethod> {
  @override
  PaymentMethod build() => PaymentMethod.cod;

  void select(PaymentMethod method) => state = method;
}
