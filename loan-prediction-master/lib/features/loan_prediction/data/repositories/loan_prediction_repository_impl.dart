import 'dart:math' as math;
import '../../../financial_info/domain/entities/financial_profile.dart';
import '../../../loan_requirement/domain/entities/loan_requirement.dart';
import '../../domain/entities/prediction_result.dart';
import '../../domain/repositories/loan_prediction_repository.dart';

class LoanPredictionRepositoryImpl implements LoanPredictionRepository {
  @override
  PredictionResult evaluateEligibility({
    required FinancialProfile financialProfile,
    required LoanRequirement loanRequirement,
  }) {
    final double monthlyRate = loanRequirement.annualInterestRate / 12 / 100;
    final int months = loanRequirement.tenureMonths;
    final double emi = monthlyRate == 0
        ? loanRequirement.loanAmount / months
        : loanRequirement.loanAmount *
              monthlyRate *
              math.pow(1 + monthlyRate, months) /
              (math.pow(1 + monthlyRate, months) - 1);

    final double totalIncome = financialProfile.totalMonthlyIncome <= 0
        ? 1
        : financialProfile.totalMonthlyIncome;
    final double totalEmiBurden = financialProfile.existingMonthlyEmi + emi;
    final double dtiRatio = (totalEmiBurden / totalIncome) * 100;

    double score = 50;
    if (financialProfile.creditScore >= 750) {
      score += 24;
    } else if (financialProfile.creditScore >= 700) {
      score += 14;
    } else if (financialProfile.creditScore >= 650) {
      score += 4;
    } else {
      score -= 18;
    }

    if (dtiRatio <= 35) {
      score += 18;
    } else if (dtiRatio <= 50) {
      score += 6;
    } else {
      score -= 20;
    }

    if (financialProfile.yearsOfExperience >= 3) {
      score += 6;
    }
    if (financialProfile.creditUtilizationPercent <= 30) {
      score += 5;
    } else {
      score -= 8;
    }
    if (financialProfile.missedPaymentsLastYear > 0) {
      score -= financialProfile.missedPaymentsLastYear * 8;
    }

    final double probability = score.clamp(12, 97);
    final bool isEligible = probability >= 60;
    final String riskBand = probability >= 75
        ? 'Low Risk'
        : probability >= 55
        ? 'Moderate Risk'
        : 'High Risk';

    final factors = <PredictionFactor>[
      PredictionFactor(
        title: 'Credit Score (${financialProfile.creditScore})',
        impact: financialProfile.creditScore >= 720 ? '+24% weight' : '-12% weight',
        description: financialProfile.creditScore >= 720
            ? 'Strong repayment history boosts lender confidence.'
            : 'Improving credit score above 720 significantly raises approval odds.',
        isPositive: financialProfile.creditScore >= 720,
      ),
      PredictionFactor(
        title: 'Debt-to-Income Ratio (${dtiRatio.toStringAsFixed(1)}%)',
        impact: dtiRatio <= 40 ? '+18% weight' : '-18% weight',
        description: dtiRatio <= 40
            ? 'Combined EMI burden stays safely within the 40% threshold.'
            : 'Total EMIs consume a high share of monthly income.',
        isPositive: dtiRatio <= 40,
      ),
      PredictionFactor(
        title:
            'Employment Stability (${financialProfile.yearsOfExperience.toStringAsFixed(1)} yrs)',
        impact: financialProfile.yearsOfExperience >= 2 ? '+6% weight' : 'Neutral',
        description:
            '${financialProfile.employmentType} profile with ${financialProfile.employerName}.',
        isPositive: financialProfile.yearsOfExperience >= 2,
      ),
      PredictionFactor(
        title:
            'Credit Utilization (${financialProfile.creditUtilizationPercent.toStringAsFixed(0)}%)',
        impact: financialProfile.creditUtilizationPercent <= 30
            ? '+5% weight'
            : '-8% weight',
        description: financialProfile.creditUtilizationPercent <= 30
            ? 'Healthy credit card utilization below 30%.'
            : 'High credit card utilization lowers eligibility score.',
        isPositive: financialProfile.creditUtilizationPercent <= 30,
      ),
    ];

    final suggestions = <String>[
      if (dtiRatio > 40)
        'Extend loan tenure by 1–2 years or reduce requested amount to bring DTI below 40%.',
      if (financialProfile.creditScore < 750)
        'Maintain 100% on-time bill payments for 6 months to push your CIBIL score past 750.',
      if (financialProfile.creditUtilizationPercent > 30)
        'Pay down revolving credit card balances to keep utilization under 30%.',
      'Upload verified income proofs (Form 16 / 3-month salary slips) to unlock preferential interest rates.',
      'Avoid submitting multiple loan inquiries within 90 days to protect your credit profile.',
    ];

    return PredictionResult(
      id: 'PRED-${DateTime.now().millisecondsSinceEpoch % 100000}',
      createdAt: DateTime.now(),
      loanAmount: loanRequirement.loanAmount,
      tenureYears: loanRequirement.tenureYears,
      interestRate: loanRequirement.annualInterestRate,
      estimatedEmi: emi,
      approvalProbability: probability,
      isEligible: isEligible,
      riskBand: riskBand,
      dtiRatio: dtiRatio,
      creditScore: financialProfile.creditScore,
      factors: factors,
      suggestions: suggestions,
    );
  }
}
