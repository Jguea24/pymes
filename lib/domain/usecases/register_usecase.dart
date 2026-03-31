import '../repositories/auth_repository.dart';

class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> call({
    required String empresaNombre,
    required String plan,
    required String email,
    required String nombre,
    required String telefono,
    required String password,
    required String confirmPassword,
  }) {
    return _repository.register(
      empresaNombre: empresaNombre,
      plan: plan,
      email: email,
      nombre: nombre,
      telefono: telefono,
      password: password,
      confirmPassword: confirmPassword,
    );
  }
}
