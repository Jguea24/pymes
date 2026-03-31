class AuthUserEntity {
  const AuthUserEntity({
    required this.email,
    this.firstName,
    this.lastName,
    this.role,
    this.isStaff,
    this.address,
    this.birthDate,
    this.phone,
    this.phoneCountryCode,
    this.photoUrl,
    this.empresaNombre,
  });

  final String email;
  final String? firstName;
  final String? lastName;
  final String? role;
  final bool? isStaff;
  final String? address;
  final String? birthDate;
  final String? phone;
  final String? phoneCountryCode;
  final String? photoUrl;
  final String? empresaNombre;

  String get fullName {
    final first = (firstName ?? '').trim();
    final last = (lastName ?? '').trim();
    final joined = '$first $last'.trim();
    return joined.isNotEmpty ? joined : email;
  }

  String get displayName {
    final value = fullName.trim();
    return value.isNotEmpty ? value : email;
  }

  AuthUserEntity copyWith({
    String? email,
    String? firstName,
    String? lastName,
    String? role,
    bool? isStaff,
    String? address,
    String? birthDate,
    String? phone,
    String? phoneCountryCode,
    String? photoUrl,
    String? empresaNombre,
  }) {
    return AuthUserEntity(
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      isStaff: isStaff ?? this.isStaff,
      address: address ?? this.address,
      birthDate: birthDate ?? this.birthDate,
      phone: phone ?? this.phone,
      phoneCountryCode: phoneCountryCode ?? this.phoneCountryCode,
      photoUrl: photoUrl ?? this.photoUrl,
      empresaNombre: empresaNombre ?? this.empresaNombre,
    );
  }

  Map<String, dynamic> toJson() {
    final nombre = fullName.trim();
    return {
      'email': email,
      'nombre': nombre.isNotEmpty ? nombre : null,
      'first_name': firstName,
      'last_name': lastName,
      'role': role,
      'is_staff': isStaff,
      'address': address,
      'birth_date': birthDate,
      'telefono': phone,
      'phone': phone,
      'phone_country_code': phoneCountryCode,
      'photo_url': photoUrl,
      'empresa_nombre': empresaNombre,
    };
  }
}
