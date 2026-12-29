import '../entities/financial_profile.dart';
import '../repositories/financial_info_repository.dart';

class SaveFinancialProfileUseCase {
  const SaveFinancialProfileUseCase(this.repository);
  final FinancialInfoRepository repository;

  FinancialProfile call(FinancialProfile profile) =>
      repository.saveProfile(profile);
}
