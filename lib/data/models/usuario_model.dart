import '../../core/utils/json_reader.dart';

class UsuarioModel {
  const UsuarioModel({
    required this.id,
    required this.email,
    this.nombre,
    this.telefono,
    this.role,
    this.isStaff,
    this.foto, // ✅ nuevo
  });

  final String id;
  final String email;
  final String? nombre;
  final String? telefono;
  final String? role;
  final bool? isStaff;
  final String? foto; // ✅ nuevo

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    final email = JsonReader.asString(json, const [
      'email',
      'correo',
      'username',
      'user_email',
    ], fallback: '');

    return UsuarioModel(
      id: JsonReader.asStringId(json, const ['id', 'uuid', 'pk']),
      email: email,
      nombre: JsonReader.asString(json, const [
        'nombre',
        'name',
        'full_name',
      ], fallback: ''),
      telefono: JsonReader.asString(json, const [
        'telefono',
        'phone',
        'phone_number',
      ], fallback: ''),
      role: JsonReader.asString(json, const ['role', 'rol'], fallback: ''),
      isStaff: JsonReader.asBool(json, const ['is_staff', 'isStaff']),
      foto: JsonReader.asString(json, const [
        'foto',
        'photo',
        'photo_url',
        'photoUrl',
      ], fallback: ''), // ✅ nuevo
    );
  }
}
