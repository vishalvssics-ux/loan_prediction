import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this.localDataSource);

  final AuthLocalDataSource localDataSource;

  @override
  AuthUser login({required String email, required String password}) {
    return localDataSource.signIn(email, password);
  }

  @override
  AuthUser register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return localDataSource.signUp(
      fullName: fullName,
      email: email,
      phone: phone,
    );
  }

  @override
  bool verifyOtp(String otp) => localDataSource.verifyOtp(otp);

  @override
  bool resetPassword(String newPassword) =>
      localDataSource.updatePassword(newPassword);

  @override
  void logout() {}
}
