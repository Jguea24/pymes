class EmpresaEntity {
  const EmpresaEntity({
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
}
