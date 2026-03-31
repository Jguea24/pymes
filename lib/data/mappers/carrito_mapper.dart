import '../../domain/entities/carrito_entity.dart';
import '../../domain/entities/carrito_item_entity.dart';
import '../models/carrito_model.dart';
import 'producto_mapper.dart';

CarritoEntity carritoToEntity(CarritoModel model) {
  return CarritoEntity(
    id: model.id,
    total: model.total,
    items: model.items.map(carritoItemToEntity).toList(),
  );
}

CarritoItemEntity carritoItemToEntity(CarritoItemModel model) {
  return CarritoItemEntity(
    id: model.id,
    producto: productoToEntity(model.producto),
    cantidad: model.cantidad,
    precioUnitario: model.precioUnitario,
    subtotal: model.subtotal,
  );
}
