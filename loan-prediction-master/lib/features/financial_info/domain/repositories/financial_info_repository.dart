import '../entities/financial_profile.dart';

abstract class FinancialInfoRepository {
  FinancialProfile getProfile();
  FinancialProfile saveProfile(FinancialProfile profile);
}
