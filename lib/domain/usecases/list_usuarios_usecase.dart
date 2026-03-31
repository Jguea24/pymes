import '../entities/usuario_entity.dart';
import '../repositories/usuarios_repository.dart';

class ListUsuariosUseCase {
  const ListUsuariosUseCase(this._repository);

  final UsuariosRepository _repository;

  Future<List<UsuarioEntity>> call() {
    return _repository.listUsuarios();
  }
}
