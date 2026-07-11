import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../data/models/category_model.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.read(dioProvider));
});

final bannersProvider = FutureProvider<List<BannerModel>>((ref) {
  return ref.read(productRepositoryProvider).getBanners();
});

final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  return ref.read(productRepositoryProvider).getCategories();
});

final featuredProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  return ref.read(productRepositoryProvider).getFeaturedProducts();
});

/// Query for a product listing: by category, by group, or all.
/// Needs value equality because it is used as a provider-family argument.
class ProductQuery {
  final String? categoryId;
  final String? group;

  const ProductQuery({this.categoryId, this.group});

  @override
  bool operator ==(Object other) =>
      other is ProductQuery &&
      other.categoryId == categoryId &&
      other.group == group;

  @override
  int get hashCode => Object.hash(categoryId, group);
}

final productListProvider =
    FutureProvider.family<List<ProductModel>, ProductQuery>((ref, query) {
      return ref
          .read(productRepositoryProvider)
          .getProducts(categoryId: query.categoryId, group: query.group);
    });

// autoDispose so stock and reviews refresh each time the product is reopened.
final productDetailProvider = FutureProvider.autoDispose
    .family<ProductModel, String>((ref, id) {
      return ref.read(productRepositoryProvider).getProductById(id);
    });

final productReviewsProvider = FutureProvider.autoDispose
    .family<List<ReviewModel>, String>((ref, productId) {
      return ref.read(productRepositoryProvider).getReviews(productId);
    });
