import '../../domain/entities/auth_user.dart';

class AuthUserModel extends AuthUser {
  const AuthUserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.phone,
    super.city,
    super.panNumber,
  });

  factory AuthUserModel.fromMap(Map<String, dynamic> map) {
    return AuthUserModel(
      id: map['id'] as String? ?? 'USR-1001',
      fullName: map['fullName'] as String? ?? 'Aarav Sharma',
      email: map['email'] as String? ?? 'aarav.sharma@credilens.ai',
      phone: map['phone'] as String? ?? '+91 98765 43210',
      city: map['city'] as String? ?? 'Bengaluru',
      panNumber: map['panNumber'] as String? ?? 'ABCDE1234F',
    );
  }
}
