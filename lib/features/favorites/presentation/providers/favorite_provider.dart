import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../catalog/data/models/product_model.dart';
import '../../data/repositories/favorite_repository.dart';

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  return FavoriteRepository(ref.read(dioProvider));
});

/// The set of favorited product ids, used to render heart toggles everywhere.
/// Empty when the user is not logged in.
class FavoriteIdsNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final loggedIn = ref.read(authRepositoryProvider).isLoggedIn;
    if (!loggedIn) return <String>{};
    return ref.read(favoriteRepositoryProvider).getFavoriteIds();
  }

  bool isFavorite(String productId) =>
      state.valueOrNull?.contains(productId) ?? false;

  /// Optimistically toggles a product, reverting on failure.
  Future<void> toggle(String productId) async {
    final current = state.valueOrNull ?? <String>{};
    final willAdd = !current.contains(productId);
    final next = {...current};
    if (willAdd) {
      next.add(productId);
    } else {
      next.remove(productId);
    }
    state = AsyncData(next);

    final repo = ref.read(favoriteRepositoryProvider);
    try {
      if (willAdd) {
        await repo.addFavorite(productId);
      } else {
        await repo.removeFavorite(productId);
      }
      // The wishlist screen list must reflect the change
      ref.invalidate(favoriteProductsProvider);
    } catch (e) {
      // Revert on error
      state = AsyncData(current);
      rethrow;
    }
  }
}

final favoriteIdsProvider =
    AsyncNotifierProvider<FavoriteIdsNotifier, Set<String>>(
      FavoriteIdsNotifier.new,
    );

/// Full product list for the wishlist screen.
final favoriteProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  return ref.read(favoriteRepositoryProvider).getFavoriteProducts();
});
