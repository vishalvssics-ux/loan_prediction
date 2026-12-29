import 'package:flutter/material.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class InterestRateSelectionScreen extends StatefulWidget {
  const InterestRateSelectionScreen({super.key});

  @override
  State<InterestRateSelectionScreen> createState() =>
      _InterestRateSelectionScreenState();
}

class _InterestRateSelectionScreenState
    extends State<InterestRateSelectionScreen> {
  double _rate = 10.5;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _rate = AppStateScope.of(context).loanRequirement.annualInterestRate;
      _initialized = true;
    }
  }

  void _next() {
    final state = AppStateScope.of(context);
    state.updateLoanRequirement(
      state.loanRequirement.copyWith(annualInterestRate: _rate),
    );
    Navigator.pushNamed(context, AppRoutes.loanRequirementSummary);
  }

  @override
  Widget build(BuildContext context) {
    return EmeraldHeaderScaffold(
      title: 'Interest Rate Selection',
      subtitle: 'Loan Requirement • Step 3 of 4',
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StepProgressHeader(
              currentStep: 3,
              totalSteps: 4,
              moduleLabel: 'Loan Requirement',
              title: 'Expected Interest Rate',
              subtitle:
                  'Typical personal loan rates range from 9.5% to 18% p.a.',
            ),
            const SizedBox(height: 22),
            SectionCard(
              child: Column(
                children: [
                  Text(
                    '${_rate.toStringAsFixed(1)}% p.a.',
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  Slider(
                    value: _rate,
                    min: 8.0,
                    max: 24.0,
                    divisions: 32,
                    onChanged: (v) => setState(() => _rate = v),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [9.5, 10.5, 12.0, 14.5, 16.0].map((r) {
                      return ChoiceChip(
                        label: Text('${r.toStringAsFixed(1)}%'),
                        selected: (_rate - r).abs() < 0.1,
                        onSelected: (_) => setState(() => _rate = r),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _next,
              child: const Text('Review Loan Summary'),
            ),
          ],
        ),
      ),
    );
  }
}
