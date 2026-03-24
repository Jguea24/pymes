import '../entities/auth_user_entity.dart';

abstract class AuthRepository {
  Future<void> register({
    required String password,
    required String confirmPassword,
    required String email,
    required String firstName,
    required String lastName,
    required String address,
    required String birthDate,
  });

  Future<AuthUserEntity?> login({
    required String email,
    required String password,
  });

  Future<AuthUserEntity?> getStoredUser();

  Future<void> logout();

  Future<bool> hasSession();
}
