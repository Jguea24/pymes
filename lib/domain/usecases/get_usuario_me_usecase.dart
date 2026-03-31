import '../entities/usuario_entity.dart';
import '../repositories/usuarios_repository.dart';

class GetUsuarioMeUseCase {
  const GetUsuarioMeUseCase(this._repository);

  final UsuariosRepository _repository;

  Future<UsuarioEntity> call() {
    return _repository.getMe();
  }
}
