import 'package:flutter/material.dart';

import 'models/category_model.dart';
import 'models/product_model.dart';

/// Static mock data used by [ProductRepository] until the real
/// Node.js/Express + MongoDB backend is ready.
class MockCatalogData {
  MockCatalogData._();

  static const List<BannerModel> banners = [
    BannerModel(
      id: 'b1',
      title: 'SALE HÈ RỰC RỠ',
      subtitle: 'Giảm đến 50% toàn bộ đồ hè',
      colorHex: 0xFFC9A227,
    ),
    BannerModel(
      id: 'b2',
      title: 'HÀNG MỚI VỀ',
      subtitle: 'Bộ sưu tập Thu Đông 2026',
      colorHex: 0xFF1E1E2E,
    ),
    BannerModel(
      id: 'b3',
      title: 'FREESHIP 0Đ',
      subtitle: 'Cho đơn hàng từ 299k',
      colorHex: 0xFF2E5E4E,
    ),
  ];

  static const List<CategoryModel> categories = [
    CategoryModel(
      id: 'c1',
      name: 'Áo thun',
      group: 'Nam',
      icon: Icons.checkroom,
    ),
    CategoryModel(
      id: 'c2',
      name: 'Áo sơ mi',
      group: 'Nam',
      icon: Icons.checkroom,
    ),
    CategoryModel(
      id: 'c3',
      name: 'Quần jeans',
      group: 'Nam',
      icon: Icons.dry_cleaning,
    ),
    CategoryModel(
      id: 'c4',
      name: 'Giày sneaker',
      group: 'Nam',
      icon: Icons.snowshoeing,
    ),
    CategoryModel(
      id: 'c5',
      name: 'Váy đầm',
      group: 'Nữ',
      icon: Icons.checkroom,
    ),
    CategoryModel(
      id: 'c6',
      name: 'Áo kiểu',
      group: 'Nữ',
      icon: Icons.checkroom,
    ),
    CategoryModel(
      id: 'c7',
      name: 'Chân váy',
      group: 'Nữ',
      icon: Icons.dry_cleaning,
    ),
    CategoryModel(
      id: 'c8',
      name: 'Túi xách',
      group: 'Nữ',
      icon: Icons.shopping_bag,
    ),
    CategoryModel(
      id: 'c9',
      name: 'Áo thun bé trai',
      group: 'Trẻ em',
      icon: Icons.child_care,
    ),
    CategoryModel(
      id: 'c10',
      name: 'Đầm bé gái',
      group: 'Trẻ em',
      icon: Icons.child_care,
    ),
    CategoryModel(
      id: 'c11',
      name: 'Giày trẻ em',
      group: 'Trẻ em',
      icon: Icons.snowshoeing,
    ),
  ];

  static const List<ProductColor> _basicColors = [
    ProductColor(name: 'Đen', hex: 0xFF212121),
    ProductColor(name: 'Trắng', hex: 0xFFFAFAFA),
    ProductColor(name: 'Xanh navy', hex: 0xFF1A237E),
  ];

  static const List<ProductColor> _warmColors = [
    ProductColor(name: 'Đỏ đô', hex: 0xFF8E24AA),
    ProductColor(name: 'Be', hex: 0xFFD7CCC8),
    ProductColor(name: 'Nâu', hex: 0xFF6D4C41),
  ];

  static const List<String> _clothSizes = ['S', 'M', 'L', 'XL'];
  static const List<String> _shoeSizes = ['38', '39', '40', '41', '42'];
  static const List<String> _kidSizes = ['3-4T', '5-6T', '7-8T'];

  static List<String> _images(String seed) => [
    'https://picsum.photos/seed/${seed}a/600/800',
    'https://picsum.photos/seed/${seed}b/600/800',
    'https://picsum.photos/seed/${seed}c/600/800',
  ];

  static final List<ProductModel> products = [
    ProductModel(
      id: 'p1',
      name: 'Áo thun nam basic cotton',
      categoryId: 'c1',
      price: 199000,
      oldPrice: 259000,
      description:
          'Áo thun nam chất liệu cotton 100%, thoáng mát, form regular fit dễ mặc. Phù hợp mặc hàng ngày, đi chơi, đi làm.',
      rating: 4.6,
      reviewCount: 128,
      sizes: _clothSizes,
      colors: _basicColors,
      imageUrls: _images('p1'),
      isFeatured: true,
      createdIndex: 18,
    ),
    ProductModel(
      id: 'p2',
      name: 'Áo thun nam graphic oversize',
      categoryId: 'c1',
      price: 249000,
      description:
          'Áo thun oversize in hình graphic cá tính, chất cotton dày dặn, đứng form.',
      rating: 4.4,
      reviewCount: 86,
      sizes: _clothSizes,
      colors: _basicColors,
      imageUrls: _images('p2'),
      createdIndex: 17,
    ),
    ProductModel(
      id: 'p3',
      name: 'Áo sơ mi nam dài tay Oxford',
      categoryId: 'c2',
      price: 349000,
      oldPrice: 429000,
      description:
          'Sơ mi Oxford dài tay, vải cotton pha chống nhăn, phù hợp công sở và dạo phố.',
      rating: 4.7,
      reviewCount: 214,
      sizes: _clothSizes,
      colors: _basicColors,
      imageUrls: _images('p3'),
      isFeatured: true,
      createdIndex: 16,
    ),
    ProductModel(
      id: 'p4',
      name: 'Quần jeans nam slim fit',
      categoryId: 'c3',
      price: 459000,
      description:
          'Quần jeans slim fit co giãn nhẹ, màu xanh đậm dễ phối đồ, bền màu sau nhiều lần giặt.',
      rating: 4.5,
      reviewCount: 167,
      sizes: ['29', '30', '31', '32', '34'],
      colors: [
        ProductColor(name: 'Xanh đậm', hex: 0xFF283593),
        ProductColor(name: 'Đen', hex: 0xFF212121),
      ],
      imageUrls: _images('p4'),
      createdIndex: 15,
    ),
    ProductModel(
      id: 'p5',
      name: 'Giày sneaker nam cổ thấp',
      categoryId: 'c4',
      price: 699000,
      oldPrice: 899000,
      description:
          'Sneaker cổ thấp đế cao su êm nhẹ, da tổng hợp dễ vệ sinh, phối đồ nào cũng hợp.',
      rating: 4.8,
      reviewCount: 342,
      sizes: _shoeSizes,
      colors: [
        ProductColor(name: 'Trắng', hex: 0xFFFAFAFA),
        ProductColor(name: 'Đen', hex: 0xFF212121),
      ],
      imageUrls: _images('p5'),
      isFeatured: true,
      createdIndex: 14,
    ),
    ProductModel(
      id: 'p6',
      name: 'Váy đầm nữ hoa nhí vintage',
      categoryId: 'c5',
      price: 389000,
      oldPrice: 459000,
      description:
          'Đầm hoa nhí phong cách vintage, vải voan 2 lớp mềm mại, tôn dáng.',
      rating: 4.7,
      reviewCount: 256,
      sizes: _clothSizes,
      colors: _warmColors,
      imageUrls: _images('p6'),
      isFeatured: true,
      createdIndex: 13,
    ),
    ProductModel(
      id: 'p7',
      name: 'Đầm maxi đi biển',
      categoryId: 'c5',
      price: 429000,
      description:
          'Đầm maxi dáng dài thướt tha, chất vải lụa mát, họa tiết nhiệt đới nổi bật.',
      rating: 4.3,
      reviewCount: 74,
      sizes: _clothSizes,
      colors: _warmColors,
      imageUrls: _images('p7'),
      createdIndex: 12,
    ),
    ProductModel(
      id: 'p8',
      name: 'Áo kiểu nữ tay bồng',
      categoryId: 'c6',
      price: 279000,
      description:
          'Áo kiểu tay bồng nhẹ nhàng nữ tính, vải đũi thoáng mát, dễ phối với chân váy hoặc jeans.',
      rating: 4.5,
      reviewCount: 118,
      sizes: _clothSizes,
      colors: _warmColors,
      imageUrls: _images('p8'),
      createdIndex: 11,
    ),
    ProductModel(
      id: 'p9',
      name: 'Chân váy chữ A lưng cao',
      categoryId: 'c7',
      price: 259000,
      oldPrice: 319000,
      description:
          'Chân váy chữ A lưng cao tôn dáng, có lớp lót trong, khóa kéo sau tiện lợi.',
      rating: 4.6,
      reviewCount: 93,
      sizes: _clothSizes,
      colors: _basicColors,
      imageUrls: _images('p9'),
      createdIndex: 10,
    ),
    ProductModel(
      id: 'p10',
      name: 'Túi xách nữ đeo chéo mini',
      categoryId: 'c8',
      price: 329000,
      description:
          'Túi đeo chéo mini da PU cao cấp, nhiều ngăn tiện dụng, dây đeo điều chỉnh được.',
      rating: 4.4,
      reviewCount: 61,
      sizes: ['Freesize'],
      colors: _warmColors,
      imageUrls: _images('p10'),
      isFeatured: true,
      createdIndex: 9,
    ),
    ProductModel(
      id: 'p11',
      name: 'Áo thun bé trai in khủng long',
      categoryId: 'c9',
      price: 129000,
      description:
          'Áo thun cotton mềm mịn cho bé trai, hình in khủng long ngộ nghĩnh, không phai màu.',
      rating: 4.8,
      reviewCount: 145,
      sizes: _kidSizes,
      colors: _basicColors,
      imageUrls: _images('p11'),
      createdIndex: 8,
    ),
    ProductModel(
      id: 'p12',
      name: 'Đầm bé gái công chúa',
      categoryId: 'c10',
      price: 219000,
      oldPrice: 269000,
      description:
          'Đầm công chúa nhiều tầng cho bé gái, vải tuyn mềm không ngứa, phù hợp đi tiệc.',
      rating: 4.9,
      reviewCount: 203,
      sizes: _kidSizes,
      colors: _warmColors,
      imageUrls: _images('p12'),
      isFeatured: true,
      createdIndex: 7,
    ),
    ProductModel(
      id: 'p13',
      name: 'Giày thể thao trẻ em quai dán',
      categoryId: 'c11',
      price: 249000,
      description:
          'Giày thể thao quai dán tiện lợi cho bé tự mang, đế chống trượt an toàn.',
      rating: 4.7,
      reviewCount: 88,
      sizes: ['28', '29', '30', '31', '32'],
      colors: _basicColors,
      imageUrls: _images('p13'),
      createdIndex: 6,
    ),
    ProductModel(
      id: 'p14',
      name: 'Áo polo nam phối viền',
      categoryId: 'c1',
      price: 289000,
      description:
          'Áo polo vải cá sấu co giãn 4 chiều, phối viền cổ tay lịch lãm.',
      rating: 4.5,
      reviewCount: 132,
      sizes: _clothSizes,
      colors: _basicColors,
      imageUrls: _images('p14'),
      createdIndex: 5,
    ),
    ProductModel(
      id: 'p15',
      name: 'Áo sơ mi nữ lụa công sở',
      categoryId: 'c6',
      price: 319000,
      description:
          'Sơ mi lụa mềm rũ sang trọng, thấm hút tốt, chuẩn form công sở.',
      rating: 4.6,
      reviewCount: 97,
      sizes: _clothSizes,
      colors: _warmColors,
      imageUrls: _images('p15'),
      createdIndex: 4,
    ),
    ProductModel(
      id: 'p16',
      name: 'Quần jeans nữ ống rộng',
      categoryId: 'c7',
      price: 399000,
      oldPrice: 489000,
      description:
          'Jeans ống rộng lưng cao che khuyết điểm, chất denim mềm không gò bó.',
      rating: 4.4,
      reviewCount: 156,
      sizes: ['26', '27', '28', '29', '30'],
      colors: [
        ProductColor(name: 'Xanh nhạt', hex: 0xFF90CAF9),
        ProductColor(name: 'Đen', hex: 0xFF212121),
      ],
      imageUrls: _images('p16'),
      createdIndex: 3,
    ),
  ];

  static const List<ReviewModel> genericReviews = [
    ReviewModel(
      author: 'Minh Anh',
      rating: 5,
      comment: 'Chất vải đẹp, form chuẩn, giao hàng nhanh. Rất đáng tiền!',
      date: '02/07/2026',
    ),
    ReviewModel(
      author: 'Quốc Bảo',
      rating: 4,
      comment: 'Sản phẩm ổn trong tầm giá, màu hơi khác ảnh một chút.',
      date: '28/06/2026',
    ),
    ReviewModel(
      author: 'Thu Hà',
      rating: 5,
      comment: 'Mua lần 2 rồi, shop tư vấn size nhiệt tình.',
      date: '15/06/2026',
    ),
  ];
}
