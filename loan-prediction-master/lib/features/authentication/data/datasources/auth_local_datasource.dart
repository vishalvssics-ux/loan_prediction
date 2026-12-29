import '../models/auth_user_model.dart';

class AuthLocalDataSource {
  AuthUserModel _currentUser = const AuthUserModel(
    id: 'USR-1001',
    fullName: 'Aarav Sharma',
    email: 'aarav.sharma@credilens.ai',
    phone: '+91 98765 43210',
  );

  AuthUserModel signIn(String email, String password) {
    if (email.trim().isNotEmpty) {
      final String namePart = email.split('@').first.replaceAll('.', ' ');
      final String titleCase = namePart
          .split(' ')
          .where((e) => e.isNotEmpty)
          .map((e) => '${e[0].toUpperCase()}${e.substring(1)}')
          .join(' ');
      _currentUser = AuthUserModel(
        id: _currentUser.id,
        fullName: titleCase.isEmpty ? _currentUser.fullName : titleCase,
        email: email.trim(),
        phone: _currentUser.phone,
        city: _currentUser.city,
        panNumber: _currentUser.panNumber,
      );
    }
    return _currentUser;
  }

  AuthUserModel signUp({
    required String fullName,
    required String email,
    required String phone,
  }) {
    _currentUser = AuthUserModel(
      id: 'USR-${DateTime.now().millisecondsSinceEpoch % 10000}',
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
    );
    return _currentUser;
  }

  bool verifyOtp(String otp) => otp.trim().length >= 4;

  bool updatePassword(String newPassword) => newPassword.trim().length >= 6;
}
