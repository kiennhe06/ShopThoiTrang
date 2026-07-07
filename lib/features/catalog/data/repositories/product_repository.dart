import '../mock_catalog_data.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

/// Catalog data source.
///
/// Mock implementation with simulated network delay. When the
/// Node.js/Express + MongoDB backend is ready, replace method bodies
/// with Dio calls — screens and providers stay unchanged.
class ProductRepository {
  static const _delay = Duration(milliseconds: 500);

  Future<List<BannerModel>> getBanners() async {
    await Future<void>.delayed(_delay);
    return MockCatalogData.banners;
  }

  Future<List<CategoryModel>> getCategories() async {
    await Future<void>.delayed(_delay);
    return MockCatalogData.categories;
  }

  Future<List<ProductModel>> getFeaturedProducts() async {
    await Future<void>.delayed(_delay);
    return MockCatalogData.products.where((p) => p.isFeatured).toList();
  }

  /// Products of one category, or of a whole group (Nam/Nữ/Trẻ em),
  /// or everything when both are null.
  Future<List<ProductModel>> getProducts({
    String? categoryId,
    String? group,
  }) async {
    await Future<void>.delayed(_delay);
    Iterable<ProductModel> result = MockCatalogData.products;

    if (categoryId != null) {
      result = result.where((p) => p.categoryId == categoryId);
    } else if (group != null) {
      final idsInGroup = MockCatalogData.categories
          .where((c) => c.group == group)
          .map((c) => c.id)
          .toSet();
      result = result.where((p) => idsInGroup.contains(p.categoryId));
    }
    return result.toList();
  }

  Future<ProductModel> getProductById(String id) async {
    await Future<void>.delayed(_delay);
    return MockCatalogData.products.firstWhere(
      (p) => p.id == id,
      orElse: () => throw Exception('Không tìm thấy sản phẩm'),
    );
  }

  Future<List<ReviewModel>> getReviews(String productId) async {
    await Future<void>.delayed(_delay);
    return MockCatalogData.genericReviews;
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    await Future<void>.delayed(_delay);
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return MockCatalogData.products
        .where((p) => p.name.toLowerCase().contains(q))
        .toList();
  }

  /// Instant name suggestions while the user is typing (no delay).
  List<String> getSearchSuggestions(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return MockCatalogData.products
        .where((p) => p.name.toLowerCase().contains(q))
        .map((p) => p.name)
        .take(5)
        .toList();
  }

  CategoryModel? findCategory(String id) {
    for (final c in MockCatalogData.categories) {
      if (c.id == id) return c;
    }
    return null;
  }
}
