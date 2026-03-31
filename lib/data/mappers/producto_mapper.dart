import '../../domain/entities/producto_entity.dart';
import '../models/producto_model.dart';

ProductoEntity productoToEntity(ProductoModel model) {
  return ProductoEntity(
    id: model.id,
    nombre: model.nombre,
    precio: model.precio,
    stock: model.stock,
    descripcion: model.descripcion,
    foto: model.foto,
  );
}
