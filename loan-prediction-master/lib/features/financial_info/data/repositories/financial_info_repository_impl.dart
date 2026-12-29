import '../../domain/entities/financial_profile.dart';
import '../../domain/repositories/financial_info_repository.dart';

class FinancialInfoRepositoryImpl implements FinancialInfoRepository {
  FinancialProfile _cached = const FinancialProfile();

  @override
  FinancialProfile getProfile() => _cached;

  @override
  FinancialProfile saveProfile(FinancialProfile profile) {
    _cached = profile;
    return _cached;
  }
}
