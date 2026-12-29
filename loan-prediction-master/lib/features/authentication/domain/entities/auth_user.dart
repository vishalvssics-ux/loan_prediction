class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    this.city = '',
    this.panNumber = '',
    this.kycStatus = '',
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String city;
  final String panNumber;
  final String kycStatus;

  AuthUser copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? city,
    String? panNumber,
    String? kycStatus,
  }) {
    return AuthUser(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      panNumber: panNumber ?? this.panNumber,
      kycStatus: kycStatus ?? this.kycStatus,
    );
  }
}
