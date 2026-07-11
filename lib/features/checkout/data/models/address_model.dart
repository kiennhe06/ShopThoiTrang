/// A saved shipping address from the backend.
class AddressModel {
  final String id;
  final String fullName;
  final String phone;
  final String street;
  final String ward;
  final String district;
  final String city;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.street,
    required this.ward,
    required this.district,
    required this.city,
    this.isDefault = false,
  });

  String get fullAddress => [
    street,
    ward,
    district,
    city,
  ].where((part) => part.isNotEmpty).join(', ');

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['_id'] as String,
      fullName: json['fullName'] as String,
      phone: json['phone'] as String,
      street: json['street'] as String,
      ward: json['ward'] as String? ?? '',
      district: json['district'] as String? ?? '',
      city: json['city'] as String,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}

/// Result of placing an order — shown on the success screen.
class OrderResult {
  final String code;
  final int subtotal;
  final int shippingFee;
  final int total;
  final String paymentMethod;

  const OrderResult({
    required this.code,
    required this.subtotal,
    required this.shippingFee,
    required this.total,
    required this.paymentMethod,
  });

  factory OrderResult.fromJson(Map<String, dynamic> json) {
    return OrderResult(
      code: json['code'] as String,
      subtotal: (json['subtotal'] as num).toInt(),
      shippingFee: (json['shippingFee'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      paymentMethod: json['paymentMethod'] as String? ?? 'cod',
    );
  }
}
