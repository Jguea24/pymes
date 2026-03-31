import '../../domain/entities/pedido_entity.dart';
import '../models/pedido_model.dart';

PedidoEntity pedidoToEntity(PedidoModel model) {
  return PedidoEntity(
    id: model.id,
    clienteNombre: model.clienteNombre,
    clienteTelefono: model.clienteTelefono,
    direccion: model.direccion,
    latitud: model.latitud,
    longitud: model.longitud,
    estado: model.estado,
    ventanaInicio: model.ventanaInicio?.isNotEmpty == true
        ? model.ventanaInicio
        : null,
    ventanaFin:
        model.ventanaFin?.isNotEmpty == true ? model.ventanaFin : null,
    notas: model.notas?.isNotEmpty == true ? model.notas : null,
  );
}
