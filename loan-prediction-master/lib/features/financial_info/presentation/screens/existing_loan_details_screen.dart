import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/widgets/common_widgets.dart';

class ExistingLoanDetailsScreen extends StatefulWidget {
  const ExistingLoanDetailsScreen({super.key});

  @override
  State<ExistingLoanDetailsScreen> createState() =>
      _ExistingLoanDetailsScreenState();
}

class _ExistingLoanDetailsScreenState extends State<ExistingLoanDetailsScreen> {
  bool _hasExistingLoans = false;
  final _countController = TextEditingController();
  final _emiController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final p = context.read<AppState>().financialProfile;
      _hasExistingLoans = p.hasExistingLoans;
      if (p.existingLoanCount > 0) {
        _countController.text = '${p.existingLoanCount}';
      }
      if (p.existingMonthlyEmi > 0) {
        _emiController.text = p.existingMonthlyEmi.toStringAsFixed(0);
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _countController.dispose();
    _emiController.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    final state = context.read<AppState>();
    await state.updateFinancialProfile(
      state.financialProfile.copyWith(
        hasExistingLoans: _hasExistingLoans,
        existingLoanCount: _hasExistingLoans
            ? (int.tryParse(_countController.text.trim()) ?? 0)
            : 0,
        existingMonthlyEmi: _hasExistingLoans
            ? (double.tryParse(_emiController.text.trim()) ?? 0)
            : 0,
      ),
    );
    if (!mounted) return;
    Navigator.pushNamed(context, AppRoutes.creditScoreDetails);
  }

  @override
  Widget build(BuildContext context) {
    return EmeraldHeaderScaffold(
      title: 'Existing Loans',
      subtitle: 'Financial Information • Step 4 of 6',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StepProgressHeader(
              currentStep: 4,
              totalSteps: 6,
              moduleLabel: 'Financial Information',
              title: 'Existing Loan Details',
              subtitle:
                  'Enter any current active EMIs to compute your Debt-to-Income ratio.',
            ),
            const SizedBox(height: 20),
            SectionCard(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Do you have any active loans?',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('Home, auto, education, or personal loans'),
                value: _hasExistingLoans,
                onChanged: (v) => setState(() => _hasExistingLoans = v),
              ),
            ),
            if (_hasExistingLoans) ...[
              const SizedBox(height: 16),
              LabeledField(
                label: 'Number of Active Loans',
                controller: _countController,
                hint: 'Enter active loan count',
                icon: Icons.format_list_numbered_rounded,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Total Existing Monthly EMIs (₹)',
                controller: _emiController,
                hint: 'Enter total monthly EMI',
                icon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
              ),
            ],
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _next,
              child: const Text('Continue to Credit Score'),
            ),
          ],
        ),
      ),
    );
  }
}
