class EmiSummary {
  const EmiSummary({
    required this.principal,
    required this.annualInterestRate,
    required this.tenureYears,
    required this.monthlyEmi,
    required this.totalInterest,
    required this.totalPayment,
  });

  final double principal;
  final double annualInterestRate;
  final int tenureYears;
  final double monthlyEmi;
  final double totalInterest;
  final double totalPayment;
}
