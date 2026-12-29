import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class LoanRequirementSummaryScreen extends StatelessWidget {
  const LoanRequirementSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final req = state.loanRequirement;
    final emi = state.latestEmi;

    return EmeraldHeaderScaffold(
      title: 'Loan Requirement Summary',
      subtitle: 'Loan Requirement • Step 4 of 4',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StepProgressHeader(
              currentStep: 4,
              totalSteps: 4,
              moduleLabel: 'Loan Requirement',
              title: 'Loan Requirement Summary',
              subtitle:
                  'Verify your loan parameters before running AI eligibility prediction.',
            ),
            const SizedBox(height: 20),
            SectionCard(
              child: Column(
                children: [
                  InfoRow(
                    label: 'Loan Amount',
                    value: AppFormatters.currency(req.loanAmount),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Loan Tenure',
                    value: '${req.tenureYears} Years (${req.tenureMonths} mo)',
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Interest Rate',
                    value: '${req.annualInterestRate.toStringAsFixed(1)}% p.a.',
                  ),
                  const Divider(),
                  InfoRow(label: 'Purpose', value: req.purpose),
                  if (emi != null) ...[
                    const Divider(),
                    InfoRow(
                      label: 'Estimated Monthly EMI',
                      value: AppFormatters.currency(emi.monthlyEmi),
                      highlight: true,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.predictionConfirmation,
              ),
              child: const Text('Proceed to AI Prediction Confirmation'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.loanAmountSelection,
              ),
              child: const Text('Edit Loan Requirements'),
            ),
          ],
        ),
      ),
    );
  }
}
