class UsuarioEntity {
  const UsuarioEntity({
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

  String get displayName {
    final name = (nombre ?? '').trim();
    return name.isNotEmpty ? name : email;
  }
}
