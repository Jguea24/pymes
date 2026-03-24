import '../../core/storage/token_storage.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_ds.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required TokenStorage tokenStorage,
  }) : _remoteDataSource = remoteDataSource,
       _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<void> register({
    required String password,
    required String confirmPassword,
    required String email,
    required String firstName,
    required String lastName,
    required String address,
    required String birthDate,
  }) {
    return _remoteDataSource.register(
      password: password,
      confirmPassword: confirmPassword,
      email: email,
      firstName: firstName,
      lastName: lastName,
      address: address,
      birthDate: birthDate,
    );
  }

  @override
  Future<AuthUserEntity?> login({
    required String email,
    required String password,
  }) async {
    final tokens = await _remoteDataSource.login(
      email: email,
      password: password,
    );

    await _tokenStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );

    final user = tokens.user;
    if (user != null) {
      await _tokenStorage.saveUserProfile(user);
      return _mapToAuthUserEntity(user);
    }

    return null;
  }

  @override
  Future<AuthUserEntity?> getStoredUser() async {
    final user = await _tokenStorage.readUserProfile();
    if (user == null) {
      return null;
    }
    return _mapToAuthUserEntity(user);
  }

  @override
  Future<bool> hasSession() {
    return _tokenStorage.hasSession();
  }

  @override
  Future<void> logout() {
    return _tokenStorage.clearTokens();
  }

  AuthUserEntity _mapToAuthUserEntity(Map<String, dynamic> data) {
    final email =
        (data['email'] ?? data['username'] ?? data['user_email'] ?? '')
            .toString();

    return AuthUserEntity(
      email: email,
      firstName: data['first_name']?.toString() ?? data['firstName']?.toString(),
      lastName: data['last_name']?.toString() ?? data['lastName']?.toString(),
      role: data['role']?.toString(),
      isStaff: data['is_staff'] == true,
    );
  }
}
