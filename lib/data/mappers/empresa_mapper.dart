import '../../domain/entities/empresa_entity.dart';
import '../models/empresa_model.dart';

EmpresaEntity empresaToEntity(EmpresaModel model) {
  return EmpresaEntity(
    id: model.id,
    nombre: model.nombre,
    plan: model.plan?.isNotEmpty == true ? model.plan : null,
    telefono: model.telefono?.isNotEmpty == true ? model.telefono : null,
    email: model.email?.isNotEmpty == true ? model.email : null,
  );
}
