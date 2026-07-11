import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/category_model.dart';
import '../providers/catalog_provider.dart';

/// Categories tab: categories grouped by audience (Nam / Nữ / Trẻ em).
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Danh mục')),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Có lỗi xảy ra: $e'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.invalidate(categoriesProvider),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
        data: (categories) {
          // Preserve insertion order of groups: Nam, Nữ, Trẻ em
          final groups = <String, List<CategoryModel>>{};
          for (final c in categories) {
            groups.putIfAbsent(c.group, () => []).add(c);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: groups.entries.expand((entry) {
              return [
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 12),
                  child: Row(
                    children: [
                      Text(
                        entry.key,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => context.push(
                          Uri(
                            path: AppRoutes.productList,
                            queryParameters: {'group': entry.key},
                          ).toString(),
                        ),
                        child: const Text('Xem tất cả'),
                      ),
                    ],
                  ),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: entry.value.length,
                  itemBuilder: (context, index) {
                    final category = entry.value[index];
                    return GestureDetector(
                      onTap: () => context.push(
                        Uri(
                          path: AppRoutes.productList,
                          queryParameters: {'categoryId': category.id},
                        ).toString(),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.palette.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: context.palette.inputFill),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              category.icon,
                              size: 30,
                              color: AppColors.accent,
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Text(
                                category.name,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ];
            }).toList(),
          );
        },
      ),
    );
  }
}
