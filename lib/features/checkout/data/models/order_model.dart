import '../../../../core/constants/api_constants.dart';

/// A single line inside an order (snapshot taken when the order was placed).
class OrderItemModel {
  final String productId;
  final String name;
  final String imageUrl;
  final int price;
  final String size;
  final String color;
  final int quantity;

  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.size,
    required this.color,
    required this.quantity,
  });

  int get lineTotal => price * quantity;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: json['productId'] as String? ?? '',
      name: json['name'] as String,
      imageUrl: ApiConstants.resolveImageUrl(json['imageUrl'] as String? ?? ''),
      price: (json['price'] as num).toInt(),
      size: json['size'] as String? ?? '',
      color: json['color'] as String? ?? '',
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}

/// Snapshot of the shipping address stored on the order.
class OrderAddress {
  final String fullName;
  final String phone;
  final String street;
  final String ward;
  final String district;
  final String city;

  const OrderAddress({
    required this.fullName,
    required this.phone,
    required this.street,
    required this.ward,
    required this.district,
    required this.city,
  });

  String get fullAddress => [
    street,
    ward,
    district,
    city,
  ].where((part) => part.isNotEmpty).join(', ');

  factory OrderAddress.fromJson(Map<String, dynamic> json) {
    return OrderAddress(
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      street: json['street'] as String,
      ward: json['ward'] as String? ?? '',
      district: json['district'] as String? ?? '',
      city: json['city'] as String,
    );
  }
}

/// A placed order returned by GET /api/orders and /api/orders/:id.
class OrderModel {
  final String id;
  final String code;
  final List<OrderItemModel> items;
  final OrderAddress shippingAddress;
  final String paymentMethod;
  final int subtotal;
  final int shippingFee;
  final int total;
  final String status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.code,
    required this.items,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.subtotal,
    required this.shippingFee,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['_id'] as String,
      code: json['code'] as String,
      items: ((json['items'] as List?) ?? [])
          .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      shippingAddress: OrderAddress.fromJson(
        json['shippingAddress'] as Map<String, dynamic>,
      ),
      paymentMethod: json['paymentMethod'] as String? ?? 'cod',
      subtotal: (json['subtotal'] as num).toInt(),
      shippingFee: (json['shippingFee'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      status: json['status'] as String? ?? 'pending',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
