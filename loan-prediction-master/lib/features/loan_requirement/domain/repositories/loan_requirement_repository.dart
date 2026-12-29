import '../entities/loan_requirement.dart';

abstract class LoanRequirementRepository {
  LoanRequirement getRequirement();
  LoanRequirement saveRequirement(LoanRequirement requirement);
}
