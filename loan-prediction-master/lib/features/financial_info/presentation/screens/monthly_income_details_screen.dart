import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class MonthlyIncomeDetailsScreen extends StatefulWidget {
  const MonthlyIncomeDetailsScreen({super.key});

  @override
  State<MonthlyIncomeDetailsScreen> createState() =>
      _MonthlyIncomeDetailsScreenState();
}

class _MonthlyIncomeDetailsScreenState
    extends State<MonthlyIncomeDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _salaryController = TextEditingController();
  final _otherIncomeController = TextEditingController();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _salaryController.addListener(() => setState(() {}));
    _otherIncomeController.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final p = context.read<AppState>().financialProfile;
      if (p.monthlySalary > 0) {
        _salaryController.text = p.monthlySalary.toStringAsFixed(0);
      }
      if (p.otherMonthlyIncome > 0) {
        _otherIncomeController.text = p.otherMonthlyIncome.toStringAsFixed(0);
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _otherIncomeController.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    final state = context.read<AppState>();
    await state.updateFinancialProfile(
      state.financialProfile.copyWith(
        monthlySalary: double.tryParse(_salaryController.text.trim()) ?? 0,
        otherMonthlyIncome:
            double.tryParse(_otherIncomeController.text.trim()) ?? 0,
      ),
    );
    if (!mounted) return;
    Navigator.pushNamed(context, AppRoutes.existingLoanDetails);
  }

  @override
  Widget build(BuildContext context) {
    final salary = double.tryParse(_salaryController.text.trim()) ?? 0;
    final other = double.tryParse(_otherIncomeController.text.trim()) ?? 0;

    return EmeraldHeaderScaffold(
      title: 'Monthly Income',
      subtitle: 'Financial Information • Step 3 of 6',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StepProgressHeader(
                currentStep: 3,
                totalSteps: 6,
                moduleLabel: 'Financial Information',
                title: 'Monthly Income Details',
                subtitle: 'Enter your net take-home income after taxes.',
              ),
              const SizedBox(height: 22),
              LabeledField(
                label: 'Net Monthly Salary / Business Income (₹)',
                controller: _salaryController,
                hint: 'Enter monthly income',
                icon: Icons.currency_rupee_rounded,
                keyboardType: TextInputType.number,
                validator: (v) {
                  final val = double.tryParse(v?.trim() ?? '');
                  if (val == null || val <= 0) {
                    return 'Enter a valid monthly income';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Other Monthly Income (Optional) (₹)',
                controller: _otherIncomeController,
                hint: 'Enter additional monthly income',
                icon: Icons.add_chart_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 18),
              SectionCard(
                child: InfoRow(
                  label: 'Total Monthly Income',
                  value: AppFormatters.currency(salary + other),
                  highlight: true,
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _next,
                child: const Text('Continue to Existing Loans'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
