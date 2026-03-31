import '../../core/utils/json_reader.dart';

class EmpresaModel {
  const EmpresaModel({
    required this.id,
    required this.nombre,
    this.plan,
    this.telefono,
    this.email,
  });

  final String id;
  final String nombre;
  final String? plan;
  final String? telefono;
  final String? email;

  factory EmpresaModel.fromJson(Map<String, dynamic> json) {
    return EmpresaModel(
      id: JsonReader.asStringId(json, const ['id', 'uuid', 'pk']),
      nombre: JsonReader.asString(
        json,
        const ['nombre', 'empresa_nombre', 'name'],
        fallback: 'Empresa',
      ),
      plan: JsonReader.asString(json, const ['plan', 'plan_name'], fallback: ''),
      telefono: JsonReader.asString(
        json,
        const ['telefono', 'phone', 'phone_number'],
        fallback: '',
      ),
      email: JsonReader.asString(
        json,
        const ['email', 'correo'],
        fallback: '',
      ),
    );
  }
}
