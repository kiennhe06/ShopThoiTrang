import 'package:dio/dio.dart';

import '../models/location_model.dart';

/// Thrown when the address lookup service is unreachable.
class LocationException implements Exception {
  final String message;

  const LocationException(this.message);

  @override
  String toString() => message;
}

/// Fetches Vietnamese administrative units from the public open-api.
/// Uses its own Dio (no auth) since it is a third-party endpoint.
class LocationRepository {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://provinces.open-api.vn',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  Future<List<Province>> getProvinces() async {
    try {
      final response = await _dio.get('/api/v2/');
      return (response.data as List)
          .map((e) => Province.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException {
      throw const LocationException('Không tải được danh sách tỉnh/thành');
    }
  }

  Future<List<Ward>> getWards(int provinceCode) async {
    try {
      final response = await _dio.get(
        '/api/v2/p/$provinceCode',
        queryParameters: {'depth': 2},
      );
      final wards = (response.data['wards'] as List?) ?? [];
      return wards
          .map((e) => Ward.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException {
      throw const LocationException('Không tải được danh sách phường/xã');
    }
  }
}
