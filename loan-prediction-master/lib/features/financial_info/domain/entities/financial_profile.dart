class FinancialProfile {
  const FinancialProfile({
    this.age = 29,
    this.maritalStatus = 'Single',
    this.dependents = 1,
    this.education = 'Graduate',
    this.employmentType = 'Salaried',
    this.employerName = 'Infosys Technologies',
    this.yearsOfExperience = 5,
    this.monthlySalary = 95000,
    this.otherMonthlyIncome = 10000,
    this.hasExistingLoans = true,
    this.existingLoanCount = 1,
    this.existingMonthlyEmi = 12000,
    this.creditScore = 765,
    this.creditUtilizationPercent = 24,
    this.missedPaymentsLastYear = 0,
    this.housingExpense = 18000,
    this.livingExpense = 14000,
    this.otherExpenses = 6000,
  });

  final int age;
  final String maritalStatus;
  final int dependents;
  final String education;
  final String employmentType;
  final String employerName;
  final double yearsOfExperience;
  final double monthlySalary;
  final double otherMonthlyIncome;
  final bool hasExistingLoans;
  final int existingLoanCount;
  final double existingMonthlyEmi;
  final int creditScore;
  final double creditUtilizationPercent;
  final int missedPaymentsLastYear;
  final double housingExpense;
  final double livingExpense;
  final double otherExpenses;

  double get totalMonthlyIncome => monthlySalary + otherMonthlyIncome;
  double get totalMonthlyExpenses =>
      housingExpense + livingExpense + otherExpenses;
  double get netMonthlyDisposable =>
      (totalMonthlyIncome - totalMonthlyExpenses - existingMonthlyEmi)
          .clamp(0, double.infinity);

  FinancialProfile copyWith({
    int? age,
    String? maritalStatus,
    int? dependents,
    String? education,
    String? employmentType,
    String? employerName,
    double? yearsOfExperience,
    double? monthlySalary,
    double? otherMonthlyIncome,
    bool? hasExistingLoans,
    int? existingLoanCount,
    double? existingMonthlyEmi,
    int? creditScore,
    double? creditUtilizationPercent,
    int? missedPaymentsLastYear,
    double? housingExpense,
    double? livingExpense,
    double? otherExpenses,
  }) {
    return FinancialProfile(
      age: age ?? this.age,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      dependents: dependents ?? this.dependents,
      education: education ?? this.education,
      employmentType: employmentType ?? this.employmentType,
      employerName: employerName ?? this.employerName,
      yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      monthlySalary: monthlySalary ?? this.monthlySalary,
      otherMonthlyIncome: otherMonthlyIncome ?? this.otherMonthlyIncome,
      hasExistingLoans: hasExistingLoans ?? this.hasExistingLoans,
      existingLoanCount: existingLoanCount ?? this.existingLoanCount,
      existingMonthlyEmi: existingMonthlyEmi ?? this.existingMonthlyEmi,
      creditScore: creditScore ?? this.creditScore,
      creditUtilizationPercent:
          creditUtilizationPercent ?? this.creditUtilizationPercent,
      missedPaymentsLastYear:
          missedPaymentsLastYear ?? this.missedPaymentsLastYear,
      housingExpense: housingExpense ?? this.housingExpense,
      livingExpense: livingExpense ?? this.livingExpense,
      otherExpenses: otherExpenses ?? this.otherExpenses,
    );
  }
}
