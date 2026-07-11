import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/checkout_provider.dart';

/// Pick how to pay. Bank transfer and MoMo are placeholders for now —
/// every method results in a normal order on the backend.
class PaymentMethodScreen extends ConsumerWidget {
  const PaymentMethodScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(paymentMethodProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Phương thức thanh toán')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: PaymentMethod.values.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final method = PaymentMethod.values[index];
          final isSelected = method == selected;
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              ref.read(paymentMethodProvider.notifier).select(method);
              context.pop();
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.palette.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColors.accent
                      : context.palette.inputFill,
                  width: isSelected ? 1.6 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(method.icon, color: AppColors.accent),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      method.label,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle, color: AppColors.accent),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
