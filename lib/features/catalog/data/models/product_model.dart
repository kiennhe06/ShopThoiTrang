import '../../../../core/constants/api_constants.dart';

/// A selectable product color (display name + ARGB hex value).
class ProductColor {
  final String name;
  final int hex;

  const ProductColor({required this.name, required this.hex});

  factory ProductColor.fromJson(Map<String, dynamic> json) {
    return ProductColor(name: json['name'] as String, hex: json['hex'] as int);
  }
}

/// A single technical specification (e.g. "Chất liệu" -> "Cotton").
class ProductSpec {
  final String key;
  final String value;

  const ProductSpec({required this.key, required this.value});

  factory ProductSpec.fromJson(Map<String, dynamic> json) {
    return ProductSpec(
      key: json['key'] as String? ?? '',
      value: json['value'] as String? ?? '',
    );
  }
}

/// A customer review shown on the product detail screen.
class ReviewModel {
  final String author;
  final double rating;
  final String comment;
  final String date;

  /// Shop's public reply to this review, if any.
  final String? adminReply;
  final String? replyDate;

  const ReviewModel({
    required this.author,
    required this.rating,
    required this.comment,
    required this.date,
    this.adminReply,
    this.replyDate,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final reply = json['adminReply'] as String?;
    return ReviewModel(
      author: json['author'] as String,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String? ?? '',
      date: _formatDate(json['createdAt'] as String?),
      adminReply: (reply != null && reply.isNotEmpty) ? reply : null,
      replyDate: _formatDate(json['replyDate'] as String?),
    );
  }

  static String _formatDate(String? iso) {
    final parsed = iso == null ? null : DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return '';
    final dd = parsed.day.toString().padLeft(2, '0');
    final mm = parsed.month.toString().padLeft(2, '0');
    return '$dd/$mm/${parsed.year}';
  }
}

class ProductModel {
  final String id;
  final String name;
  final String categoryId;
  final int price;
  final int? oldPrice;
  final String description;
  final double rating;
  final int reviewCount;
  final List<String> sizes;
  final List<ProductColor> colors;
  final List<String> imageUrls;
  final bool isFeatured;
  final int stock;
  final int soldCount;
  final List<ProductSpec> specifications;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.price,
    this.oldPrice,
    required this.description,
    required this.rating,
    required this.reviewCount,
    required this.sizes,
    required this.colors,
    required this.imageUrls,
    this.isFeatured = false,
    this.stock = 0,
    this.soldCount = 0,
    this.specifications = const [],
    required this.createdAt,
  });

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  int get discountPercent =>
      hasDiscount ? (((oldPrice! - price) / oldPrice!) * 100).round() : 0;

  bool get inStock => stock > 0;

  /// True when stock is running low (but not zero) — used for an urgency hint.
  bool get isLowStock => stock > 0 && stock <= 5;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      price: (json['price'] as num).toInt(),
      oldPrice: (json['oldPrice'] as num?)?.toInt(),
      description: json['description'] as String? ?? '',
      rating: (json['rating'] as num? ?? 0).toDouble(),
      reviewCount: (json['reviewCount'] as num? ?? 0).toInt(),
      sizes: ((json['sizes'] as List?) ?? []).cast<String>(),
      colors: ((json['colors'] as List?) ?? [])
          .map((c) => ProductColor.fromJson(c as Map<String, dynamic>))
          .toList(),
      imageUrls: ((json['imageUrls'] as List?) ?? [])
          .cast<String>()
          .map(ApiConstants.resolveImageUrl)
          .toList(),
      isFeatured: json['isFeatured'] as bool? ?? false,
      stock: (json['stock'] as num? ?? 0).toInt(),
      soldCount: (json['soldCount'] as num? ?? 0).toInt(),
      specifications: ((json['specifications'] as List?) ?? [])
          .map((s) => ProductSpec.fromJson(s as Map<String, dynamic>))
          .toList(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// A promotional banner on the home screen.
class BannerModel {
  final String id;
  final String title;
  final String subtitle;
  final int colorHex;

  const BannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.colorHex,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['_id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      colorHex: (json['colorHex'] as num).toInt(),
    );
  }
}
