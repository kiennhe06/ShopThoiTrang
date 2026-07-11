/// One line in the shopping cart, persisted locally as JSON.
class CartItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final int price;
  final String size;
  final String color;
  final int quantity;

  /// Whether this line is ticked for checkout (Shopee-style selection).
  final bool selected;

  const CartItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.size,
    required this.color,
    this.quantity = 1,
    this.selected = true,
  });

  /// Same product + size + color merge into one cart line.
  String get key => '$productId|$size|$color';

  int get lineTotal => price * quantity;

  CartItemModel copyWith({int? quantity, bool? selected}) {
    return CartItemModel(
      productId: productId,
      name: name,
      imageUrl: imageUrl,
      price: price,
      size: size,
      color: color,
      quantity: quantity ?? this.quantity,
      selected: selected ?? this.selected,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: json['productId'] as String,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String,
      price: json['price'] as int,
      size: json['size'] as String,
      color: json['color'] as String,
      quantity: json['quantity'] as int,
      selected: json['selected'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'imageUrl': imageUrl,
    'price': price,
    'size': size,
    'color': color,
    'quantity': quantity,
    'selected': selected,
  };
}
