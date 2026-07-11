import 'package:dio/dio.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../catalog/data/models/product_model.dart';

/// Thrown when a favorites request fails with a user-facing message.
class FavoriteException implements Exception {
  final String message;

  const FavoriteException(this.message);

  @override
  String toString() => message;
}

/// Wishlist backed by the ShopBanHang backend (requires login).
class FavoriteRepository {
  final Dio _dio;

  FavoriteRepository(this._dio);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw FavoriteException(friendlyDioMessage(e));
    }
  }

  Future<List<ProductModel>> getFavoriteProducts() {
    return _guard(() async {
      final response = await _dio.get('/api/favorites');
      return (response.data['data'] as List)
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  Future<Set<String>> getFavoriteIds() {
    return _guard(() async {
      final response = await _dio.get('/api/favorites/ids');
      return (response.data['data'] as List).cast<String>().toSet();
    });
  }

  Future<void> addFavorite(String productId) {
    return _guard(() => _dio.post('/api/favorites/$productId'));
  }

  Future<void> removeFavorite(String productId) {
    return _guard(() => _dio.delete('/api/favorites/$productId'));
  }
}
