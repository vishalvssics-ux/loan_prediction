import 'package:flutter/material.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class LoanAmountSelectionScreen extends StatefulWidget {
  const LoanAmountSelectionScreen({super.key});

  @override
  State<LoanAmountSelectionScreen> createState() =>
      _LoanAmountSelectionScreenState();
}

class _LoanAmountSelectionScreenState extends State<LoanAmountSelectionScreen> {
  double _amount = 500000;
  String _purpose = 'Debt Consolidation';
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final req = AppStateScope.of(context).loanRequirement;
      _amount = req.loanAmount;
      _purpose = req.purpose;
      _initialized = true;
    }
  }

  void _next() {
    final state = AppStateScope.of(context);
    state.updateLoanRequirement(
      state.loanRequirement.copyWith(loanAmount: _amount, purpose: _purpose),
    );
    Navigator.pushNamed(context, AppRoutes.loanTenureSelection);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loan Amount Selection')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StepProgressHeader(
              currentStep: 1,
              totalSteps: 4,
              moduleLabel: 'Loan Requirement',
              title: 'How much do you need?',
              subtitle: 'Choose your desired personal loan principal amount.',
            ),
            const SizedBox(height: 22),
            SectionCard(
              child: Column(
                children: [
                  Text(
                    AppFormatters.currency(_amount),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  Slider(
                    value: _amount,
                    min: 50000,
                    max: 2500000,
                    divisions: 49,
                    onChanged: (v) => setState(() => _amount = v),
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Text('₹50,000'), Text('₹25,00,000')],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              initialValue: _purpose,
              decoration: const InputDecoration(
                labelText: 'Loan Purpose',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: const [
                'Debt Consolidation',
                'Home Renovation',
                'Medical Emergency',
                'Education',
                'Wedding / Travel',
              ]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) =>
                  setState(() => _purpose = v ?? 'Debt Consolidation'),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _next,
              child: const Text('Continue to Loan Tenure'),
            ),
          ],
        ),
      ),
    );
  }
}
