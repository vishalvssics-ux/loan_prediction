import 'package:flutter/material.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class LoanTenureSelectionScreen extends StatefulWidget {
  const LoanTenureSelectionScreen({super.key});

  @override
  State<LoanTenureSelectionScreen> createState() =>
      _LoanTenureSelectionScreenState();
}

class _LoanTenureSelectionScreenState extends State<LoanTenureSelectionScreen> {
  int _tenureYears = 5;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _tenureYears = AppStateScope.of(context).loanRequirement.tenureYears;
      _initialized = true;
    }
  }

  void _next() {
    final state = AppStateScope.of(context);
    state.updateLoanRequirement(
      state.loanRequirement.copyWith(tenureYears: _tenureYears),
    );
    Navigator.pushNamed(context, AppRoutes.interestRateSelection);
  }

  @override
  Widget build(BuildContext context) {
    return EmeraldHeaderScaffold(
      title: 'Loan Tenure Selection',
      subtitle: 'Loan Requirement • Step 2 of 4',
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StepProgressHeader(
              currentStep: 2,
              totalSteps: 4,
              moduleLabel: 'Loan Requirement',
              title: 'Select Repayment Tenure',
              subtitle:
                  'Longer tenures reduce monthly EMI but increase total interest.',
            ),
            const SizedBox(height: 22),
            SectionCard(
              child: Column(
                children: [
                  Text(
                    '$_tenureYears Years (${_tenureYears * 12} Months)',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  Slider(
                    value: _tenureYears.toDouble(),
                    min: 1,
                    max: 7,
                    divisions: 6,
                    onChanged: (v) => setState(() => _tenureYears = v.round()),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [1, 2, 3, 4, 5, 6, 7].map((yr) {
                      final selected = yr == _tenureYears;
                      return ChoiceChip(
                        label: Text('${yr}Y'),
                        selected: selected,
                        onSelected: (_) => setState(() => _tenureYears = yr),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _next,
              child: const Text('Continue to Interest Rate'),
            ),
          ],
        ),
      ),
    );
  }
}
