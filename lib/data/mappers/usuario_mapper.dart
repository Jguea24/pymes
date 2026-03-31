import '../../domain/entities/usuario_entity.dart';
import '../models/usuario_model.dart';

UsuarioEntity usuarioToEntity(UsuarioModel model) {
  return UsuarioEntity(
    id: model.id,
    email: model.email,
    nombre: model.nombre?.isNotEmpty == true ? model.nombre : null,
    telefono: model.telefono?.isNotEmpty == true ? model.telefono : null,
    role: model.role?.isNotEmpty == true ? model.role : null,
    isStaff: model.isStaff,
    foto: model.foto?.isNotEmpty == true ? model.foto : null, // ✅ nuevo
  );
}
