class AuthUserEntity {
  const AuthUserEntity({
    required this.email,
    this.firstName,
    this.lastName,
    this.role,
    this.isStaff,
  });

  final String email;
  final String? firstName;
  final String? lastName;
  final String? role;
  final bool? isStaff;

  String get fullName {
    final first = (firstName ?? '').trim();
    final last = (lastName ?? '').trim();
    final joined = '$first $last'.trim();
    return joined.isNotEmpty ? joined : email;
  }
}
