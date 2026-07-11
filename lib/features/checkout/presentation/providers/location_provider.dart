import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/location_model.dart';
import '../../data/repositories/location_repository.dart';

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepository();
});

final provincesProvider = FutureProvider<List<Province>>((ref) {
  return ref.read(locationRepositoryProvider).getProvinces();
});

/// Wards of a given province code.
final wardsProvider = FutureProvider.family<List<Ward>, int>((ref, code) {
  return ref.read(locationRepositoryProvider).getWards(code);
});
