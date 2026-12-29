import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class EmiCalculatorScreen extends StatefulWidget {
  const EmiCalculatorScreen({super.key});

  @override
  State<EmiCalculatorScreen> createState() => _EmiCalculatorScreenState();
}

class _EmiCalculatorScreenState extends State<EmiCalculatorScreen> {
  final _amountController = TextEditingController();
  final _rateController = TextEditingController();
  final _tenureController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    _tenureController.dispose();
    super.dispose();
  }

  Future<void> _calculate() async {
    final principal = double.tryParse(_amountController.text) ?? 0;
    final rate = double.tryParse(_rateController.text) ?? -1;
    final years = int.tryParse(_tenureController.text) ?? 0;
    if (principal <= 0 || rate < 0 || years <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid loan values')),
      );
      return;
    }
    final appState = context.read<AppState>();
    final result = await appState.calculateEmi(
      principal: principal,
      annualInterestRate: rate,
      tenureYears: years,
    );
    if (!mounted) return;
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(appState.lastError ?? 'Failed to calculate EMI'),
        ),
      );
      return;
    }
    Navigator.pushNamed(context, AppRoutes.emiCalculationResult);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final recentEmis = state.emiHistory;

    return Scaffold(
      appBar: AppBar(title: const Text('EMI Calculator')),
      body: RefreshIndicator(
        onRefresh: () => context.read<AppState>().fetchEmiHistory(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Calculate Your Monthly EMI',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Estimate monthly repayment and check loan affordability.',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              LabeledField(
                label: 'Loan Amount (₹)',
                controller: _amountController,
                hint: 'Enter loan principal',
                icon: Icons.currency_rupee_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Annual Interest Rate (%)',
                controller: _rateController,
                hint: 'Enter annual interest rate',
                icon: Icons.percent_rounded,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Loan Tenure (Years)',
                controller: _tenureController,
                hint: 'Enter tenure in years',
                icon: Icons.calendar_month_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 26),
              ElevatedButton(
                onPressed: _calculate,
                child: const Text('Calculate EMI'),
              ),
              if (recentEmis.isNotEmpty) ...[
                const SizedBox(height: 28),
                const Text(
                  'Recent EMI Calculations',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                ...recentEmis.take(5).map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SectionCard(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${AppFormatters.currency(item.principal)} • ${item.tenureYears} yrs',
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${item.annualInterestRate.toStringAsFixed(1)}% p.a.',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${AppFormatters.currency(item.monthlyEmi)}/mo',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
