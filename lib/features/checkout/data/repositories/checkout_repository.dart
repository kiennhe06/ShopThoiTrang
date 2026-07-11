import 'package:dio/dio.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../cart/data/models/cart_item_model.dart';
import '../models/address_model.dart';

/// Thrown when a checkout request fails with a user-facing message.
class CheckoutException implements Exception {
  final String message;

  const CheckoutException(this.message);

  @override
  String toString() => message;
}

/// Addresses and orders — ShopBanHang backend (requires login).
class CheckoutRepository {
  final Dio _dio;

  CheckoutRepository(this._dio);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw CheckoutException(friendlyDioMessage(e));
    }
  }

  Future<List<AddressModel>> getAddresses() {
    return _guard(() async {
      final response = await _dio.get('/api/addresses');
      return (response.data['data'] as List)
          .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  Future<AddressModel> createAddress({
    required String fullName,
    required String phone,
    required String street,
    required String ward,
    required String district,
    required String city,
  }) {
    return _guard(() async {
      final response = await _dio.post(
        '/api/addresses',
        data: {
          'fullName': fullName,
          'phone': phone,
          'street': street,
          'ward': ward,
          'district': district,
          'city': city,
        },
      );
      return AddressModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    });
  }

  Future<void> deleteAddress(String id) {
    return _guard(() => _dio.delete('/api/addresses/$id'));
  }

  Future<OrderResult> createOrder({
    required String addressId,
    required String paymentMethod,
    required List<CartItemModel> items,
  }) {
    return _guard(() async {
      final response = await _dio.post(
        '/api/orders',
        data: {
          'addressId': addressId,
          'paymentMethod': paymentMethod,
          'items': items
              .map(
                (item) => {
                  'productId': item.productId,
                  'size': item.size,
                  'color': item.color,
                  'quantity': item.quantity,
                },
              )
              .toList(),
        },
      );
      return OrderResult.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    });
  }
}
