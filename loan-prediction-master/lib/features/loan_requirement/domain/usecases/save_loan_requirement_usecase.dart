import '../entities/loan_requirement.dart';
import '../repositories/loan_requirement_repository.dart';

class SaveLoanRequirementUseCase {
  const SaveLoanRequirementUseCase(this.repository);
  final LoanRequirementRepository repository;

  LoanRequirement call(LoanRequirement requirement) =>
      repository.saveRequirement(requirement);
}
