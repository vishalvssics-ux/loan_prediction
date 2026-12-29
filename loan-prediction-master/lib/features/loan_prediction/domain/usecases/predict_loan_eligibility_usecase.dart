import '../../../financial_info/domain/entities/financial_profile.dart';
import '../../../loan_requirement/domain/entities/loan_requirement.dart';
import '../entities/prediction_result.dart';
import '../repositories/loan_prediction_repository.dart';

class PredictLoanEligibilityUseCase {
  const PredictLoanEligibilityUseCase(this.repository);
  final LoanPredictionRepository repository;

  PredictionResult call({
    required FinancialProfile financialProfile,
    required LoanRequirement loanRequirement,
  }) {
    return repository.evaluateEligibility(
      financialProfile: financialProfile,
      loanRequirement: loanRequirement,
    );
  }
}
