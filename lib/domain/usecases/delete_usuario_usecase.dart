import '../repositories/usuarios_repository.dart';

class DeleteUsuarioUseCase {
  const DeleteUsuarioUseCase(this._repository);

  final UsuariosRepository _repository;

  Future<void> call(String id) {
    return _repository.deleteUsuario(id);
  }
}
