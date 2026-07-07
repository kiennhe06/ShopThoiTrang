import 'package:flutter/material.dart';

/// A product category, grouped by audience (Nam / Nữ / Trẻ em).
class CategoryModel {
  final String id;
  final String name;
  final String group;
  final IconData icon;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.group,
    required this.icon,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      group: json['group'] as String,
      // Backend only sends an icon key; map it to a Material icon here
      icon: _iconFromKey(json['icon'] as String?),
    );
  }

  static IconData _iconFromKey(String? key) {
    switch (key) {
      case 'shirt':
        return Icons.checkroom;
      case 'pants':
        return Icons.dry_cleaning;
      case 'shoes':
        return Icons.snowshoeing;
      case 'accessory':
        return Icons.watch;
      default:
        return Icons.category;
    }
  }
}
