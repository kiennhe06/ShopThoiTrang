import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

export '../../../../core/providers/app_providers.dart'
    show sharedPreferencesProvider;

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.read(sharedPreferencesProvider),
    ref.read(dioProvider),
  );
});

/// Async state for auth actions: idle (null data), loading, or error.
class AuthNotifier extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncValue.loading();
    try {
      await action();
      state = const AsyncValue.data(null);
      return true;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<bool> login(String email, String password) =>
      _run(() => _repo.login(email: email, password: password));

  Future<bool> register(String name, String email, String password) =>
      _run(() => _repo.register(name: name, email: email, password: password));

  Future<bool> sendResetEmail(String email) =>
      _run(() => _repo.sendResetEmail(email: email));

  Future<bool> resetPassword(String email, String otp, String newPassword) =>
      _run(
        () => _repo.resetPassword(
          email: email,
          otp: otp,
          newPassword: newPassword,
        ),
      );
}

final authProvider = NotifierProvider<AuthNotifier, AsyncValue<void>>(
  AuthNotifier.new,
);

/// Profile of the currently logged-in user; refetched after login/logout
/// via `ref.invalidate(currentUserProvider)`.
final currentUserProvider = FutureProvider<UserModel>((ref) {
  return ref.read(authRepositoryProvider).getProfile();
});
