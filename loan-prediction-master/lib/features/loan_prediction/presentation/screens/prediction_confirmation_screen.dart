import 'package:flutter/material.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class PredictionConfirmationScreen extends StatelessWidget {
  const PredictionConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final fin = state.financialProfile;
    final req = state.loanRequirement;

    return EmeraldHeaderScaffold(
      title: 'Prediction Confirmation',
      subtitle: 'Review your inputs before running AI analysis',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Confirm Assessment Inputs',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Our AI model will analyze these financial and loan parameters to compute your eligibility.',
              style: TextStyle(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Financial Profile',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InfoRow(
                    label: 'Monthly Income',
                    value: AppFormatters.currency(fin.totalMonthlyIncome),
                  ),
                  InfoRow(
                    label: 'Existing EMIs',
                    value: AppFormatters.currency(fin.existingMonthlyEmi),
                  ),
                  InfoRow(
                    label: 'Credit Score',
                    value: '${fin.creditScore} / 900',
                  ),
                  InfoRow(
                    label: 'Monthly Expenses',
                    value: AppFormatters.currency(fin.totalMonthlyExpenses),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Requested Loan',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InfoRow(
                    label: 'Principal Amount',
                    value: AppFormatters.currency(req.loanAmount),
                  ),
                  InfoRow(
                    label: 'Tenure & Rate',
                    value:
                        '${req.tenureYears} yrs @ ${req.annualInterestRate.toStringAsFixed(1)}%',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.aiPredictionProcessing,
              ),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Run AI Eligibility Prediction'),
            ),
          ],
        ),
      ),
    );
  }
}
