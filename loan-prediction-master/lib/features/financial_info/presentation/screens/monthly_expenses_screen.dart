import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class MonthlyExpensesScreen extends StatefulWidget {
  const MonthlyExpensesScreen({super.key});

  @override
  State<MonthlyExpensesScreen> createState() => _MonthlyExpensesScreenState();
}

class _MonthlyExpensesScreenState extends State<MonthlyExpensesScreen> {
  final _housingController = TextEditingController();
  final _livingController = TextEditingController();
  final _otherController = TextEditingController();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _housingController.addListener(() => setState(() {}));
    _livingController.addListener(() => setState(() {}));
    _otherController.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final p = context.read<AppState>().financialProfile;
      if (p.housingExpense > 0) {
        _housingController.text = p.housingExpense.toStringAsFixed(0);
      }
      if (p.livingExpense > 0) {
        _livingController.text = p.livingExpense.toStringAsFixed(0);
      }
      if (p.otherExpenses > 0) {
        _otherController.text = p.otherExpenses.toStringAsFixed(0);
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _housingController.dispose();
    _livingController.dispose();
    _otherController.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    final state = context.read<AppState>();
    await state.updateFinancialProfile(
      state.financialProfile.copyWith(
        housingExpense: double.tryParse(_housingController.text.trim()) ?? 0,
        livingExpense: double.tryParse(_livingController.text.trim()) ?? 0,
        otherExpenses: double.tryParse(_otherController.text.trim()) ?? 0,
      ),
    );
    if (!mounted) return;
    Navigator.pushNamed(context, AppRoutes.loanAmountSelection);
  }

  @override
  Widget build(BuildContext context) {
    final total =
        (double.tryParse(_housingController.text.trim()) ?? 0) +
        (double.tryParse(_livingController.text.trim()) ?? 0) +
        (double.tryParse(_otherController.text.trim()) ?? 0);

    return EmeraldHeaderScaffold(
      title: 'Monthly Expenses',
      subtitle: 'Financial Information • Step 6 of 6',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StepProgressHeader(
              currentStep: 6,
              totalSteps: 6,
              moduleLabel: 'Financial Information',
              title: 'Monthly Expenses',
              subtitle: 'Enter your recurring monthly household expenses.',
            ),
            const SizedBox(height: 22),
            LabeledField(
              label: 'Rent / Housing Expense (₹)',
              controller: _housingController,
              hint: 'Enter housing expense',
              icon: Icons.home_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Food, Utilities & Transport (₹)',
              controller: _livingController,
              hint: 'Enter living expense',
              icon: Icons.shopping_bag_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            LabeledField(
              label: 'Insurance & Other Expenses (₹)',
              controller: _otherController,
              hint: 'Enter other monthly expenses',
              icon: Icons.receipt_long_outlined,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 18),
            SectionCard(
              child: InfoRow(
                label: 'Estimated Monthly Expenses',
                value: AppFormatters.currency(total),
                highlight: true,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _next,
              child: const Text('Continue to Loan Requirement'),
            ),
          ],
        ),
      ),
    );
  }
}
