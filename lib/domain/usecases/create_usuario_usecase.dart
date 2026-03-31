import '../entities/usuario_entity.dart';
import '../entities/usuario_input_entity.dart';
import '../repositories/usuarios_repository.dart';

class CreateUsuarioUseCase {
  const CreateUsuarioUseCase(this._repository);

  final UsuariosRepository _repository;

  Future<UsuarioEntity> call(UsuarioInputEntity input) {
    return _repository.createUsuario(input);
  }
}
