import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/auth_repository.dart';
import '../data/user_model.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository());

final authControllerProvider =
    NotifierProvider<AuthController, AsyncValue<UserModel?>>(() {
  return AuthController(null);
});

class AuthController extends Notifier<AsyncValue<UserModel?>> {
  late final AuthRepository repo;

  AuthController(AuthRepository? repository) {
    repo = repository ?? AuthRepository();
  }

  @override
  AsyncValue<UserModel?> build() {
    return const AsyncData(null);
  }

  Future<void> login(String username, String password) async {
    state = const AsyncLoading();
    try {
      final user = await repo.login(username, password);
      state = AsyncData(user);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
