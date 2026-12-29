import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class PredictionHistoryScreen extends StatelessWidget {
  const PredictionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final history = state.assessmentHistory;

    return Scaffold(
      appBar: AppBar(title: const Text('Prediction History')),
      body: RefreshIndicator(
        onRefresh: () => context.read<AppState>().fetchPredictionHistory(),
        child: history.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 60),
                  EmptyStateCard(
                    icon: Icons.history_rounded,
                    title: 'No Assessment History',
                    message:
                        'Run an AI loan eligibility prediction to save and track your assessments.',
                    actionLabel: 'Start New Assessment',
                    onAction: () =>
                        Navigator.pushNamed(context, AppRoutes.personalDetails),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                itemCount: history.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, index) {
                  final item = history[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.predictionHistoryDetails,
                      arguments: item,
                    ),
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item.id,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                              item.isEligible
                                  ? StatusBadge.success(
                                      '${item.approvalProbability.toStringAsFixed(0)}% Eligible',
                                    )
                                  : StatusBadge.error(
                                      '${item.approvalProbability.toStringAsFixed(0)}% Low Odds',
                                    ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${AppFormatters.currency(item.loanAmount)} • ${item.tenureYears} yrs @ ${item.interestRate.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Est. EMI: ${AppFormatters.currency(item.estimatedEmi)}/mo',
                                style: const TextStyle(
                                  color: AppColors.onSurfaceVariant,
                                  fontSize: 14.5,
                                ),
                              ),
                              Text(
                                AppFormatters.shortDate(item.createdAt),
                                style: const TextStyle(
                                  color: AppColors.onSurfaceVariant,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
