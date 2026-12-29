import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class EmiCalculationResultScreen extends StatelessWidget {
  const EmiCalculationResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emi = context.watch<AppState>().latestEmi;

    if (emi == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('EMI Calculation Result')),
        body: EmptyStateCard(
          icon: Icons.calculate_outlined,
          title: 'No EMI Calculated Yet',
          message: 'Enter loan details in the EMI Calculator to view results.',
          actionLabel: 'Open EMI Calculator',
          onAction: () =>
              Navigator.pushReplacementNamed(context, AppRoutes.emiCalculator),
        ),
      );
    }

    return EmeraldHeaderScaffold(
      title: 'EMI Calculation Result',
      subtitle: 'Monthly EMI, total interest & repayment breakdown',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Text(
                    'Estimated Monthly EMI',
                    style: TextStyle(
                      fontSize: 15.5,
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppFormatters.currency(emi.monthlyEmi, decimals: 2),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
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
                    label: 'Principal Amount',
                    value: AppFormatters.currency(emi.principal),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Interest Rate',
                    value: '${emi.annualInterestRate.toStringAsFixed(1)}% p.a.',
                  ),
                  const Divider(),
                  InfoRow(label: 'Tenure', value: '${emi.tenureYears} Years'),
                  const Divider(),
                  InfoRow(
                    label: 'Total Interest Payable',
                    value: AppFormatters.currency(emi.totalInterest),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Total Repayment',
                    value: AppFormatters.currency(emi.totalPayment),
                    highlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.loanAffordabilityAnalysis,
              ),
              child: const Text('Check Loan Affordability Analysis'),
            ),
          ],
        ),
      ),
    );
  }
}
