import '../../domain/entities/loan_requirement.dart';
import '../../domain/repositories/loan_requirement_repository.dart';

class LoanRequirementRepositoryImpl implements LoanRequirementRepository {
  LoanRequirement _cached = const LoanRequirement();

  @override
  LoanRequirement getRequirement() => _cached;

  @override
  LoanRequirement saveRequirement(LoanRequirement requirement) {
    _cached = requirement;
    return _cached;
  }
}
