import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../catalog/presentation/providers/catalog_provider.dart';
import '../../../catalog/presentation/widgets/product_card_widget.dart';
import '../providers/search_provider.dart';

/// Search tab: live suggestions while typing, persisted search history,
/// and a result grid after submitting.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  List<String> _suggestions = [];
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    // Typing again after a search returns to the suggestion/history view
    if (ref.read(searchQueryProvider).isNotEmpty) {
      ref.read(searchQueryProvider.notifier).clear();
    }
    // Debounce API calls while the user is typing
    _debounce?.cancel();
    if (text.trim().isEmpty) {
      setState(() => _suggestions = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final suggestions = await ref
            .read(productRepositoryProvider)
            .getSearchSuggestions(text);
        // Ignore stale responses if the input changed meanwhile
        if (mounted && _controller.text == text) {
          setState(() => _suggestions = suggestions);
        }
      } on Exception {
        // Suggestions are best-effort; submitting the search reports errors
      }
    });
  }

  void _submit(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    _controller.text = q;
    setState(() => _suggestions = []);
    FocusScope.of(context).unfocus();
    ref.read(searchQueryProvider.notifier).submit(q);
    ref.read(searchHistoryProvider.notifier).add(q);
  }

  void _clearInput() {
    _controller.clear();
    setState(() => _suggestions = []);
    ref.read(searchQueryProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final submittedQuery = ref.watch(searchQueryProvider);
    final history = ref.watch(searchHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: false,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: _submit,
          decoration: InputDecoration(
            hintText: 'Tìm áo thun, váy đầm, giày...',
            filled: true,
            fillColor: context.palette.inputFill,
            isDense: true,
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: _clearInput,
                  ),
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
      body: submittedQuery.isNotEmpty
          ? _buildResults()
          : _suggestions.isNotEmpty
          ? _buildSuggestions()
          : _buildHistory(history),
    );
  }

  Widget _buildSuggestions() {
    return ListView.builder(
      itemCount: _suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = _suggestions[index];
        return ListTile(
          leading: const Icon(Icons.search, color: AppColors.textSecondary),
          title: Text(suggestion),
          trailing: const Icon(
            Icons.north_west,
            size: 16,
            color: AppColors.textSecondary,
          ),
          onTap: () => _submit(suggestion),
        );
      },
    );
  }

  Widget _buildHistory(List<String> history) {
    if (history.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 56, color: AppColors.textSecondary),
            SizedBox(height: 12),
            Text(
              'Nhập từ khóa để tìm sản phẩm',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Lịch sử tìm kiếm',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(searchHistoryProvider.notifier).clearAll(),
                child: const Text('Xóa tất cả'),
              ),
            ],
          ),
        ),
        ...history.map(
          (query) => ListTile(
            leading: const Icon(Icons.history, color: AppColors.textSecondary),
            title: Text(query),
            trailing: IconButton(
              icon: const Icon(
                Icons.close,
                size: 18,
                color: AppColors.textSecondary,
              ),
              onPressed: () =>
                  ref.read(searchHistoryProvider.notifier).remove(query),
            ),
            onTap: () => _submit(query),
          ),
        ),
      ],
    );
  }

  Widget _buildResults() {
    final resultsAsync = ref.watch(searchResultsProvider);

    return resultsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Có lỗi xảy ra: $e'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => ref.invalidate(searchResultsProvider),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      ),
      data: (products) {
        if (products.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off,
                  size: 56,
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 12),
                Text('Không tìm thấy sản phẩm nào'),
              ],
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.62,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) =>
              ProductCard(product: products[index]),
        );
      },
    );
  }
}
