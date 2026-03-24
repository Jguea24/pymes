import '../repositories/auth_repository.dart';

class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({
    required String email,
    required String password,
    required String confirmPassword,
    required String firstName,
    required String lastName,
    required String address,
    required String birthDate,
  }) {
    return _repository.register(
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      firstName: firstName,
      lastName: lastName,
      address: address,
      birthDate: birthDate,
    );
  }
}
