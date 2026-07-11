/// A Vietnamese province/city from provinces.open-api.vn (2-level API).
class Province {
  final int code;
  final String name;

  const Province({required this.code, required this.name});

  factory Province.fromJson(Map<String, dynamic> json) {
    return Province(
      code: (json['code'] as num).toInt(),
      name: json['name'] as String,
    );
  }
}

/// A ward within a province (the 2-level API has no district level).
class Ward {
  final String name;

  const Ward({required this.name});

  factory Ward.fromJson(Map<String, dynamic> json) {
    return Ward(name: json['name'] as String);
  }
}
