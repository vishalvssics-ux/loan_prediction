import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class LoanEligibilityResultScreen extends StatelessWidget {
  const LoanEligibilityResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final result = context.watch<AppState>().latestPrediction;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loan Eligibility Result')),
        body: EmptyStateCard(
          icon: Icons.auto_awesome_outlined,
          title: 'No Prediction Result Yet',
          message:
              'Submit your financial details and loan requirement to run an AI eligibility check.',
          actionLabel: 'Start AI Prediction',
          onAction: () => Navigator.pushReplacementNamed(
            context,
            AppRoutes.predictionConfirmation,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Loan Eligibility Result')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: result.isEligible
                    ? AppColors.primary
                    : AppColors.errorContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Icon(
                    result.isEligible
                        ? Icons.verified_rounded
                        : Icons.info_outline_rounded,
                    size: 48,
                    color: result.isEligible
                        ? AppColors.secondary
                        : AppColors.onErrorContainer,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    result.isEligible
                        ? 'High Eligibility Predicted'
                        : 'Low Eligibility Predicted',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: result.isEligible
                          ? Colors.white
                          : AppColors.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${result.approvalProbability.toStringAsFixed(0)}% Approval Probability',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w600,
                      color: result.isEligible
                          ? AppColors.secondary
                          : AppColors.onErrorContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              child: Column(
                children: [
                  InfoRow(label: 'Assessment ID', value: result.id),
                  const Divider(),
                  InfoRow(
                    label: 'Requested Amount',
                    value: AppFormatters.currency(result.loanAmount),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Estimated Monthly EMI',
                    value: AppFormatters.currency(result.estimatedEmi),
                    highlight: true,
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Debt-to-Income Ratio',
                    value: AppFormatters.percent(result.dtiRatio),
                  ),
                  const Divider(),
                  InfoRow(label: 'Risk Band', value: result.riskBand),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.predictionExplanation,
              ),
              child: const Text('View AI Prediction Explanation'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.financialImprovementSuggestions,
              ),
              child: const Text('Financial Improvement Suggestions'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.homeDashboard,
                (_) => false,
              ),
              child: const Text('Back to Home Dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}
