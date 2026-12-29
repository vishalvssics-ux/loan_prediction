import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase {
  const LoginUseCase(this.repository);
  final AuthRepository repository;

  AuthUser call({required String email, required String password}) {
    return repository.login(email: email, password: password);
  }
}

class RegisterUseCase {
  const RegisterUseCase(this.repository);
  final AuthRepository repository;

  AuthUser call({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return repository.register(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
  }
}

class VerifyOtpUseCase {
  const VerifyOtpUseCase(this.repository);
  final AuthRepository repository;

  bool call(String otp) => repository.verifyOtp(otp);
}

class ResetPasswordUseCase {
  const ResetPasswordUseCase(this.repository);
  final AuthRepository repository;

  bool call(String newPassword) => repository.resetPassword(newPassword);
}
