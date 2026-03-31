import '../../domain/entities/usuario_entity.dart';
import '../../domain/entities/usuario_input_entity.dart';
import '../../domain/repositories/usuarios_repository.dart';
import '../datasources/usuarios_remote_ds.dart';
import '../mappers/usuario_mapper.dart';

class UsuariosRepositoryImpl implements UsuariosRepository {
  UsuariosRepositoryImpl(this._remoteDataSource);

  final UsuariosRemoteDataSource _remoteDataSource;

  @override
  Future<List<UsuarioEntity>> listUsuarios() async {
    final users = await _remoteDataSource.listUsuarios();
    return users.map(usuarioToEntity).toList();
  }

  @override
  Future<UsuarioEntity> createUsuario(UsuarioInputEntity input) async {
    final user = await _remoteDataSource.createUsuario(input);
    return usuarioToEntity(user);
  }

  @override
  Future<UsuarioEntity> getUsuario(String id) async {
    final user = await _remoteDataSource.getUsuario(id);
    return usuarioToEntity(user);
  }

  @override
  Future<UsuarioEntity> updateUsuario(String id, UsuarioInputEntity input) async {
    final user = await _remoteDataSource.updateUsuario(id, input);
    return usuarioToEntity(user);
  }

  @override
  Future<void> deleteUsuario(String id) {
    return _remoteDataSource.deleteUsuario(id);
  }

  @override
  Future<UsuarioEntity> getMe() async {
    final user = await _remoteDataSource.getMe();
    return usuarioToEntity(user);
  }

  @override
  Future<UsuarioEntity> updateMe(UsuarioInputEntity input) async {
    final user = await _remoteDataSource.updateMe(input);
    return usuarioToEntity(user);
  }
}
