import '../entities/usuario_entity.dart';
import '../repositories/usuarios_repository.dart';

class GetUsuarioUseCase {
  const GetUsuarioUseCase(this._repository);

  final UsuariosRepository _repository;

  Future<UsuarioEntity> call(String id) {
    return _repository.getUsuario(id);
  }
}
