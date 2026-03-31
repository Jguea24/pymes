import '../entities/auth_user_entity.dart';

abstract class AuthRepository {
  Future<void> register({
    required String empresaNombre,
    required String plan,
    required String email,
    required String nombre,
    required String telefono,
    required String password,
    required String confirmPassword,
  });

  Future<AuthUserEntity?> login({
    required String email,
    required String password,
  });

  Future<AuthUserEntity?> getStoredUser();

  Future<void> updateStoredUser(AuthUserEntity user);

  Future<void> logout();

  Future<bool> hasSession();
}
