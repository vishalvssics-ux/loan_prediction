import '../../../loan_prediction/domain/entities/prediction_result.dart';
import '../../domain/repositories/assessment_history_repository.dart';

class AssessmentHistoryRepositoryImpl implements AssessmentHistoryRepository {
  final List<PredictionResult> _records = [
    PredictionResult(
      id: 'PRED-84210',
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
      loanAmount: 500000,
      tenureYears: 5,
      interestRate: 10.5,
      estimatedEmi: 10747,
      approvalProbability: 84,
      isEligible: true,
      riskBand: 'Low Risk',
      dtiRatio: 21.7,
      creditScore: 765,
      factors: const [
        PredictionFactor(
          title: 'Credit Score (765)',
          impact: '+24% weight',
          description: 'Strong repayment history boosts lender confidence.',
          isPositive: true,
        ),
        PredictionFactor(
          title: 'Debt-to-Income Ratio (21.7%)',
          impact: '+18% weight',
          description: 'Combined EMI stays comfortably within 40%.',
          isPositive: true,
        ),
      ],
      suggestions: const [
        'Upload verified salary slips to qualify for 0.5% lower interest rate.',
      ],
    ),
    PredictionResult(
      id: 'PRED-73905',
      createdAt: DateTime.now().subtract(const Duration(days: 19)),
      loanAmount: 1200000,
      tenureYears: 3,
      interestRate: 12.0,
      estimatedEmi: 39857,
      approvalProbability: 54,
      isEligible: false,
      riskBand: 'High Risk',
      dtiRatio: 49.4,
      creditScore: 753,
      factors: const [
        PredictionFactor(
          title: 'Debt-to-Income Ratio (49.4%)',
          impact: '-18% weight',
          description: 'Short 3-year tenure creates a heavy monthly EMI.',
          isPositive: false,
        ),
      ],
      suggestions: const [
        'Increase loan tenure to 5 years to lower monthly EMI.',
      ],
    ),
  ];

  @override
  List<PredictionResult> getHistory() => List.unmodifiable(_records);

  @override
  void addRecord(PredictionResult result) {
    _records.insert(0, result);
  }
}
