import '../entities/usuario_entity.dart';
import '../entities/usuario_input_entity.dart';
import '../repositories/usuarios_repository.dart';

class UpdateUsuarioUseCase {
  const UpdateUsuarioUseCase(this._repository);

  final UsuariosRepository _repository;

  Future<UsuarioEntity> call(String id, UsuarioInputEntity input) {
    return _repository.updateUsuario(id, input);
  }
}
