import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/product_model.dart';
import '../providers/catalog_provider.dart';
import '../widgets/product_card_widget.dart';

enum SortOption {
  newest('Mới nhất'),
  priceAsc('Giá tăng dần'),
  priceDesc('Giá giảm dần'),
  topRated('Đánh giá cao');

  final String label;
  const SortOption(this.label);
}

/// Price range filter choices shown in the filter bottom sheet.
enum PriceRange {
  all('Tất cả', null, null),
  under200('Dưới 200k', null, 200000),
  from200to400('200k - 400k', 200000, 400000),
  over400('Trên 400k', 400000, null);

  final String label;
  final int? min;
  final int? max;
  const PriceRange(this.label, this.min, this.max);

  bool contains(int price) =>
      (min == null || price >= min!) && (max == null || price < max!);
}

/// Product grid for a category or group, with local filter & sort.
class ProductListScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? group;

  const ProductListScreen({super.key, this.categoryId, this.group});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  // Local UI state only — the fetched list itself lives in Riverpod
  SortOption _sort = SortOption.newest;
  PriceRange _priceRange = PriceRange.all;

  String get _title {
    if (widget.categoryId != null) {
      final category = ref
          .read(productRepositoryProvider)
          .findCategory(widget.categoryId!);
      return category?.name ?? 'Sản phẩm';
    }
    return widget.group ?? 'Tất cả sản phẩm';
  }

  List<ProductModel> _applyFilterAndSort(List<ProductModel> products) {
    final filtered = products
        .where((p) => _priceRange.contains(p.price))
        .toList();

    switch (_sort) {
      case SortOption.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case SortOption.priceAsc:
        filtered.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceDesc:
        filtered.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.topRated:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return filtered;
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Khoảng giá',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: PriceRange.values.map((range) {
                      final selected = range == _priceRange;
                      return ChoiceChip(
                        label: Text(range.label),
                        selected: selected,
                        selectedColor: context.palette.ink,
                        labelStyle: TextStyle(
                          color: selected
                              ? context.palette.onInk
                              : context.palette.textPrimary,
                        ),
                        onSelected: (_) {
                          setSheetState(() {});
                          setState(() => _priceRange = range);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Áp dụng'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = ProductQuery(
      categoryId: widget.categoryId,
      group: widget.group,
    );
    final productsAsync = ref.watch(productListProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          // Sort menu
          PopupMenuButton<SortOption>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sắp xếp',
            initialValue: _sort,
            onSelected: (value) => setState(() => _sort = value),
            itemBuilder: (context) => SortOption.values
                .map((o) => PopupMenuItem(value: o, child: Text(o.label)))
                .toList(),
          ),
          // Filter bottom sheet
          IconButton(
            icon: Badge(
              isLabelVisible: _priceRange != PriceRange.all,
              child: const Icon(Icons.filter_list),
            ),
            tooltip: 'Lọc',
            onPressed: _openFilterSheet,
          ),
        ],
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Có lỗi xảy ra: $e'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(productListProvider(query)),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
        data: (products) {
          final visible = _applyFilterAndSort(products);
          if (visible.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 56,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(height: 12),
                  Text('Không có sản phẩm phù hợp'),
                ],
              ),
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Row(
                  children: [
                    Text(
                      '${visible.length} sản phẩm',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (_priceRange != PriceRange.all) ...[
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(
                          _priceRange.label,
                          style: const TextStyle(fontSize: 12),
                        ),
                        deleteIcon: const Icon(Icons.close, size: 16),
                        onDeleted: () =>
                            setState(() => _priceRange = PriceRange.all),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      ref.refresh(productListProvider(query).future),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.62,
                        ),
                    itemCount: visible.length,
                    itemBuilder: (context, index) =>
                        ProductCard(product: visible[index]),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
