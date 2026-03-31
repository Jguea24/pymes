import '../../core/storage/token_storage.dart';
import '../../domain/entities/auth_user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_ds.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required TokenStorage tokenStorage,
  })  : _remoteDataSource = remoteDataSource,
        _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<void> register({
    required String empresaNombre,
    required String plan,
    required String email,
    required String nombre,
    required String telefono,
    required String password,
    required String confirmPassword,
  }) {
    return _remoteDataSource.register(
      empresaNombre: empresaNombre,
      plan: plan,
      email: email,
      nombre: nombre,
      telefono: telefono,
      password: password,
      confirmPassword: confirmPassword,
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
  Future<void> updateStoredUser(AuthUserEntity user) {
    return _tokenStorage.saveUserProfile(user.toJson());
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

    final nombre = data['nombre']?.toString() ??
        data['name']?.toString() ??
        data['full_name']?.toString();

    final empresaValue = data['empresa_nombre'] ?? data['empresaName'] ?? data['empresa'];
    final empresaNombre = empresaValue is Map
        ? (empresaValue['nombre'] ?? empresaValue['name'])?.toString()
        : empresaValue?.toString();

    return AuthUserEntity(
      email: email,
      firstName: nombre ??
          data['first_name']?.toString() ??
          data['firstName']?.toString(),
      lastName: data['last_name']?.toString() ?? data['lastName']?.toString(),
      role: data['role']?.toString(),
      isStaff: data['is_staff'] == true,
      address: data['address']?.toString(),
      birthDate:
          data['birth_date']?.toString() ?? data['birthDate']?.toString(),
      phone: data['telefono']?.toString() ??
          data['phone']?.toString() ??
          data['phone_number']?.toString() ??
          data['phoneNumber']?.toString(),
      phoneCountryCode: data['phone_country_code']?.toString() ??
          data['country_code']?.toString() ??
          '+593',
      empresaNombre: empresaNombre,
      photoUrl: data['photo_url']?.toString() ??
          data['foto']?.toString() ??
          data['photo']?.toString() ??
          data['avatar']?.toString(),
    );
  }
}



