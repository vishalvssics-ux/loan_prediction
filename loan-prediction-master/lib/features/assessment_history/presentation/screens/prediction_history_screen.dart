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

    return EmeraldHeaderScaffold(
      title: 'Prediction History',
      subtitle: 'Track all your past AI loan eligibility checks',
      showBackButton: false,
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
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 108),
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
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: AppColors.secondary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.analytics_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item.id,
                                      style: const TextStyle(
                                        fontSize: 15,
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
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: (item.approvalProbability / 100)
                                        .clamp(0.0, 1.0),
                                    minHeight: 6,
                                    backgroundColor: AppColors.secondary,
                                    color: item.isEligible
                                        ? AppColors.primaryContainer
                                        : AppColors.error,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${AppFormatters.currency(item.loanAmount)} • ${item.tenureYears} yrs @ ${item.interestRate.toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'EMI: ${AppFormatters.currency(item.estimatedEmi)}/mo',
                                      style: const TextStyle(
                                        color: AppColors.onSurfaceVariant,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Text(
                                      AppFormatters.shortDate(item.createdAt),
                                      style: const TextStyle(
                                        color: AppColors.onSurfaceVariant,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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
