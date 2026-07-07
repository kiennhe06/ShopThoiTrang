/// A selectable product color (display name + ARGB hex value).
class ProductColor {
  final String name;
  final int hex;

  const ProductColor({required this.name, required this.hex});

  factory ProductColor.fromJson(Map<String, dynamic> json) {
    return ProductColor(name: json['name'] as String, hex: json['hex'] as int);
  }
}

/// A customer review shown on the product detail screen.
class ReviewModel {
  final String author;
  final double rating;
  final String comment;
  final String date;

  const ReviewModel({
    required this.author,
    required this.rating,
    required this.comment,
    required this.date,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      author: json['author'] as String,
      rating: (json['rating'] as num).toDouble(),
      comment: json['comment'] as String,
      date: json['date'] as String,
    );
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

  /// Higher = newer; used for "Mới nhất" sorting until backend sends dates.
  final int createdIndex;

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
    required this.createdIndex,
  });

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  int get discountPercent =>
      hasDiscount ? (((oldPrice! - price) / oldPrice!) * 100).round() : 0;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      categoryId: json['categoryId'] as String,
      price: json['price'] as int,
      oldPrice: json['oldPrice'] as int?,
      description: json['description'] as String,
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'] as int,
      sizes: (json['sizes'] as List).cast<String>(),
      colors: (json['colors'] as List)
          .map((c) => ProductColor.fromJson(c as Map<String, dynamic>))
          .toList(),
      imageUrls: (json['imageUrls'] as List).cast<String>(),
      isFeatured: json['isFeatured'] as bool? ?? false,
      createdIndex: json['createdIndex'] as int? ?? 0,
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
}
