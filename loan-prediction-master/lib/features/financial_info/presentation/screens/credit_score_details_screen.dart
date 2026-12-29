import 'package:flutter/material.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class CreditScoreDetailsScreen extends StatefulWidget {
  const CreditScoreDetailsScreen({super.key});

  @override
  State<CreditScoreDetailsScreen> createState() =>
      _CreditScoreDetailsScreenState();
}

class _CreditScoreDetailsScreenState extends State<CreditScoreDetailsScreen> {
  double _creditScore = 765;
  double _utilization = 24;
  int _missedPayments = 0;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final p = AppStateScope.of(context).financialProfile;
      _creditScore = p.creditScore.toDouble();
      _utilization = p.creditUtilizationPercent;
      _missedPayments = p.missedPaymentsLastYear;
      _initialized = true;
    }
  }

  void _next() {
    final state = AppStateScope.of(context);
    state.updateFinancialProfile(
      state.financialProfile.copyWith(
        creditScore: _creditScore.round(),
        creditUtilizationPercent: _utilization,
        missedPaymentsLastYear: _missedPayments,
      ),
    );
    Navigator.pushNamed(context, AppRoutes.monthlyExpenses);
  }

  @override
  Widget build(BuildContext context) {
    final band = _creditScore >= 750
        ? 'Excellent'
        : _creditScore >= 700
        ? 'Good'
        : _creditScore >= 650
        ? 'Fair'
        : 'Needs Improvement';

    return EmeraldHeaderScaffold(
      title: 'Credit Score Details',
      subtitle: 'Financial Information • Step 5 of 6',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StepProgressHeader(
              currentStep: 5,
              totalSteps: 6,
              moduleLabel: 'Financial Information',
              title: 'Credit Score Details',
              subtitle: 'Your CIBIL / Experian score strongly drives approval odds.',
            ),
            const SizedBox(height: 20),
            SectionCard(
              child: Column(
                children: [
                  Text(
                    '${_creditScore.round()}',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  StatusBadge.success('$band Credit Band'),
                  Slider(
                    value: _creditScore,
                    min: 300,
                    max: 900,
                    divisions: 60,
                    label: '${_creditScore.round()}',
                    onChanged: (v) => setState(() => _creditScore = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoRow(
                    label: 'Credit Card Utilization',
                    value: '${_utilization.round()}%',
                  ),
                  Slider(
                    value: _utilization,
                    min: 0,
                    max: 100,
                    divisions: 20,
                    onChanged: (v) => setState(() => _utilization = v),
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Missed Payments (Last 12m)',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: _missedPayments > 0
                                ? () => setState(() => _missedPayments--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$_missedPayments',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                setState(() => _missedPayments++),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _next,
              child: const Text('Continue to Monthly Expenses'),
            ),
          ],
        ),
      ),
    );
  }
}
