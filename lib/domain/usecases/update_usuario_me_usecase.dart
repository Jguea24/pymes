import '../entities/usuario_entity.dart';
import '../entities/usuario_input_entity.dart';
import '../repositories/usuarios_repository.dart';

class UpdateUsuarioMeUseCase {
  const UpdateUsuarioMeUseCase(this._repository);

  final UsuariosRepository _repository;

  Future<UsuarioEntity> call(UsuarioInputEntity input) {
    return _repository.updateMe(input);
  }
}
