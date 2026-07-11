import 'package:dio/dio.dart';

import '../../../../core/providers/app_providers.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

/// Thrown when a catalog request fails with a user-facing message.
class CatalogException implements Exception {
  final String message;

  const CatalogException(this.message);

  @override
  String toString() => message;
}

/// Catalog data source — ShopBanHang backend (Express + MongoDB).
class ProductRepository {
  final Dio _dio;

  /// Filled on getCategories(); lets screens resolve a category name
  /// synchronously (e.g. the product-list title).
  final Map<String, CategoryModel> _categoryCache = {};

  ProductRepository(this._dio);

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw CatalogException(friendlyDioMessage(e));
    }
  }

  Future<List<T>> _getList<T>(
    String path,
    T Function(Map<String, dynamic>) parse, {
    Map<String, dynamic>? query,
  }) {
    return _guard(() async {
      final response = await _dio.get(path, queryParameters: query);
      return (response.data['data'] as List)
          .map((item) => parse(item as Map<String, dynamic>))
          .toList();
    });
  }

  Future<List<BannerModel>> getBanners() =>
      _getList('/api/banners', BannerModel.fromJson);

  Future<List<CategoryModel>> getCategories() async {
    final categories = await _getList(
      '/api/categories',
      CategoryModel.fromJson,
    );
    _categoryCache
      ..clear()
      ..addEntries(categories.map((c) => MapEntry(c.id, c)));
    return categories;
  }

  Future<List<ProductModel>> getFeaturedProducts() => _getList(
    '/api/products',
    ProductModel.fromJson,
    query: {'featured': 'true'},
  );

  /// Products of one category, or of a whole group (Nam/Nữ/Trẻ em),
  /// or everything when both are null.
  Future<List<ProductModel>> getProducts({String? categoryId, String? group}) =>
      _getList(
        '/api/products',
        ProductModel.fromJson,
        query: {'categoryId': ?categoryId, 'group': ?group},
      );

  Future<ProductModel> getProductById(String id) {
    return _guard(() async {
      final response = await _dio.get('/api/products/$id');
      return ProductModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    });
  }

  Future<List<ReviewModel>> getReviews(String productId) =>
      _getList('/api/products/$productId/reviews', ReviewModel.fromJson);

  /// Submits a review for a product. Requires a logged-in user (the backend
  /// derives the author from the token).
  Future<void> addReview(
    String productId, {
    required int rating,
    required String comment,
  }) {
    return _guard(() async {
      await _dio.post(
        '/api/products/$productId/reviews',
        data: {'rating': rating, 'comment': comment},
      );
    });
  }

  Future<List<ProductModel>> searchProducts(String query) {
    if (query.trim().isEmpty) return Future.value([]);
    return _getList(
      '/api/products',
      ProductModel.fromJson,
      query: {'search': query.trim()},
    );
  }

  /// Name suggestions while the user is typing.
  Future<List<String>> getSearchSuggestions(String query) async {
    if (query.trim().isEmpty) return [];
    final products = await searchProducts(query);
    return products.map((p) => p.name).take(5).toList();
  }

  /// Sync lookup from the cache; null when categories were not loaded yet.
  CategoryModel? findCategory(String id) => _categoryCache[id];
}
