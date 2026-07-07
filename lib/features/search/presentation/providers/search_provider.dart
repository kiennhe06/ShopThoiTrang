import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../catalog/data/models/product_model.dart';
import '../../../catalog/presentation/providers/catalog_provider.dart';

/// Submitted search query ('' = nothing searched yet).
final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void submit(String query) => state = query.trim();

  void clear() => state = '';
}

/// Search results for the submitted query.
final searchResultsProvider = FutureProvider<List<ProductModel>>((ref) {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return Future.value([]);
  return ref.read(productRepositoryProvider).searchProducts(query);
});

/// Recent searches, newest first, persisted in SharedPreferences.
final searchHistoryProvider =
    NotifierProvider<SearchHistoryNotifier, List<String>>(
      SearchHistoryNotifier.new,
    );

class SearchHistoryNotifier extends Notifier<List<String>> {
  static const _maxEntries = 10;

  @override
  List<String> build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getStringList(PrefKeys.searchHistory) ?? [];
  }

  Future<void> add(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final updated = [
      q,
      ...state.where((e) => e != q),
    ].take(_maxEntries).toList();
    state = updated;
    await _persist();
  }

  Future<void> remove(String query) async {
    state = state.where((e) => e != query).toList();
    await _persist();
  }

  Future<void> clearAll() async {
    state = [];
    await _persist();
  }

  Future<void> _persist() {
    return ref
        .read(sharedPreferencesProvider)
        .setStringList(PrefKeys.searchHistory, state);
  }
}
