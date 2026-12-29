import 'dart:math' as math;
import '../entities/emi_summary.dart';

class CalculateEmiUseCase {
  const CalculateEmiUseCase();

  EmiSummary call({
    required double principal,
    required double annualInterestRate,
    required int tenureYears,
  }) {
    final int months = tenureYears * 12;
    final double monthlyRate = annualInterestRate / 12 / 100;
    final double emi = monthlyRate == 0
        ? principal / months
        : principal *
              monthlyRate *
              math.pow(1 + monthlyRate, months) /
              (math.pow(1 + monthlyRate, months) - 1);
    final double totalPayment = emi * months;
    final double totalInterest = totalPayment - principal;

    return EmiSummary(
      principal: principal,
      annualInterestRate: annualInterestRate,
      tenureYears: tenureYears,
      monthlyEmi: emi,
      totalInterest: totalInterest,
      totalPayment: totalPayment,
    );
  }
}
