import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class LoanAffordabilityAnalysisScreen extends StatelessWidget {
  const LoanAffordabilityAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final fin = state.financialProfile;
    final emi = state.latestEmi;

    if (emi == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loan Affordability Analysis')),
        body: EmptyStateCard(
          icon: Icons.account_balance_outlined,
          title: 'Calculate EMI First',
          message:
              'Calculate a loan EMI to evaluate affordability against your monthly income.',
          actionLabel: 'Go to EMI Calculator',
          onAction: () =>
              Navigator.pushReplacementNamed(context, AppRoutes.emiCalculator),
        ),
      );
    }

    final totalIncome =
        fin.totalMonthlyIncome <= 0 ? 1 : fin.totalMonthlyIncome;
    final combinedEmi = fin.existingMonthlyEmi + emi.monthlyEmi;
    final dti = (combinedEmi / totalIncome) * 100;
    final surplus =
        fin.totalMonthlyIncome - fin.totalMonthlyExpenses - combinedEmi;
    final affordable = dti <= 40 && surplus > 0;

    return EmeraldHeaderScaffold(
      title: 'Loan Affordability',
      subtitle: 'Debt-to-Income & monthly surplus analysis',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: affordable ? AppColors.primaryGradient : null,
                color: affordable ? null : AppColors.warningContainer,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: affordable
                          ? AppColors.limeAccent.withValues(alpha: 0.18)
                          : Colors.white.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      affordable
                          ? Icons.check_circle_rounded
                          : Icons.warning_amber_rounded,
                      size: 28,
                      color: affordable
                          ? AppColors.limeAccent
                          : AppColors.warning,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          affordable
                              ? 'Comfortably Affordable'
                              : 'Stretched Monthly Budget',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: affordable ? Colors.white : AppColors.warning,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Combined EMI is ${AppFormatters.percent(dti)} of your monthly income.',
                          style: TextStyle(
                            fontSize: 14,
                            color: affordable
                                ? Colors.white.withValues(alpha: 0.82)
                                : AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SectionCard(
              child: Column(
                children: [
                  InfoRow(
                    label: 'Total Monthly Income',
                    value: AppFormatters.currency(fin.totalMonthlyIncome),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Monthly Living Expenses',
                    value: AppFormatters.currency(fin.totalMonthlyExpenses),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Existing EMIs',
                    value: AppFormatters.currency(fin.existingMonthlyEmi),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'New Loan EMI',
                    value: AppFormatters.currency(emi.monthlyEmi),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Projected Monthly Surplus',
                    value: AppFormatters.currency(surplus),
                    highlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.predictionConfirmation,
              ),
              child: const Text('Run Full AI Eligibility Check'),
            ),
          ],
        ),
      ),
    );
  }
}
