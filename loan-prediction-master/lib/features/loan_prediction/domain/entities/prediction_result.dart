class PredictionFactor {
  const PredictionFactor({
    required this.title,
    required this.impact,
    required this.description,
    required this.isPositive,
  });

  final String title;
  final String impact;
  final String description;
  final bool isPositive;
}

class PredictionResult {
  const PredictionResult({
    required this.id,
    required this.createdAt,
    required this.loanAmount,
    required this.tenureYears,
    required this.interestRate,
    required this.estimatedEmi,
    required this.approvalProbability,
    required this.isEligible,
    required this.riskBand,
    required this.dtiRatio,
    required this.creditScore,
    required this.factors,
    required this.suggestions,
  });

  final String id;
  final DateTime createdAt;
  final double loanAmount;
  final int tenureYears;
  final double interestRate;
  final double estimatedEmi;
  final double approvalProbability; // 0 to 100
  final bool isEligible;
  final String riskBand; // Low Risk, Moderate Risk, High Risk
  final double dtiRatio; // percentage
  final int creditScore;
  final List<PredictionFactor> factors;
  final List<String> suggestions;
}
