import '../../../financial_info/domain/entities/financial_profile.dart';
import '../../../loan_requirement/domain/entities/loan_requirement.dart';
import '../entities/prediction_result.dart';

abstract class LoanPredictionRepository {
  PredictionResult evaluateEligibility({
    required FinancialProfile financialProfile,
    required LoanRequirement loanRequirement,
  });
}
