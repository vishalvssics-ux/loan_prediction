import '../entities/auth_user.dart';

abstract class AuthRepository {
  AuthUser login({required String email, required String password});
  AuthUser register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });
  bool verifyOtp(String otp);
  bool resetPassword(String newPassword);
  void logout();
}
