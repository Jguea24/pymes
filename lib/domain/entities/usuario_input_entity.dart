import 'dart:typed_data';

class UsuarioInputEntity {
  const UsuarioInputEntity({
    this.email,
    this.nombre,
    this.telefono,
    this.password,
    this.role,
    this.fotoBytes,
    this.fotoName,
    this.fotoPath,
  });

  final String? email;
  final String? nombre;
  final String? telefono;
  final String? password;
  final String? role;
  final Uint8List? fotoBytes;
  final String? fotoName;
  final String? fotoPath;

  bool get hasFoto {
    if (fotoBytes != null && fotoBytes!.isNotEmpty) {
      return true;
    }
    if (fotoPath != null && fotoPath!.trim().isNotEmpty) {
      return true;
    }
    return false;
  }

  Map<String, dynamic> toJson() {
    final payload = <String, dynamic>{};
    if (email != null && email!.trim().isNotEmpty) {
      payload['email'] = email!.trim();
    }
    if (nombre != null && nombre!.trim().isNotEmpty) {
      payload['nombre'] = nombre!.trim();
    }
    if (telefono != null && telefono!.trim().isNotEmpty) {
      payload['telefono'] = telefono!.trim();
    }
    if (password != null && password!.trim().isNotEmpty) {
      payload['password'] = password!.trim();
    }
    if (role != null && role!.trim().isNotEmpty) {
      payload['role'] = role!.trim();
    }
    return payload;
  }
}
