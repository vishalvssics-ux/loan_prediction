class LoanRequirement {
  const LoanRequirement({
    this.loanAmount = 500000,
    this.tenureYears = 5,
    this.annualInterestRate = 10.5,
    this.purpose = 'Debt Consolidation',
  });

  final double loanAmount;
  final int tenureYears;
  final double annualInterestRate;
  final String purpose;

  int get tenureMonths => tenureYears * 12;

  LoanRequirement copyWith({
    double? loanAmount,
    int? tenureYears,
    double? annualInterestRate,
    String? purpose,
  }) {
    return LoanRequirement(
      loanAmount: loanAmount ?? this.loanAmount,
      tenureYears: tenureYears ?? this.tenureYears,
      annualInterestRate: annualInterestRate ?? this.annualInterestRate,
      purpose: purpose ?? this.purpose,
    );
  }
}
