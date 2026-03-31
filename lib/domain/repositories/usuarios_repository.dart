import '../entities/usuario_entity.dart';
import '../entities/usuario_input_entity.dart';

abstract class UsuariosRepository {
  Future<List<UsuarioEntity>> listUsuarios();

  Future<UsuarioEntity> createUsuario(UsuarioInputEntity input);

  Future<UsuarioEntity> getUsuario(String id);

  Future<UsuarioEntity> updateUsuario(String id, UsuarioInputEntity input);

  Future<void> deleteUsuario(String id);

  Future<UsuarioEntity> getMe();

  Future<UsuarioEntity> updateMe(UsuarioInputEntity input);
}
