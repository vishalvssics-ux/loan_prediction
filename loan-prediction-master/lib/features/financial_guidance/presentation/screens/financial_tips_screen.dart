import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class FinancialTipsScreen extends StatelessWidget {
  const FinancialTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tips = context.watch<AppState>().financialTips;

    return EmeraldHeaderScaffold(
      title: 'Financial Tips',
      subtitle: 'Smart habits to strengthen loan eligibility',
      body: tips.isEmpty
          ? EmptyStateCard(
              icon: Icons.lightbulb_outline_rounded,
              title: 'No Financial Tips Yet',
              message:
                  'Financial guidance articles from the backend API will appear here once added.',
              actionLabel: 'Debt Management Suggestions',
              onAction: () => Navigator.pushNamed(
                context,
                AppRoutes.debtManagementSuggestions,
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ...tips.map(
                  (tip) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.lightbulb_outline_rounded,
                                  color: AppColors.onSecondary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              StatusBadge.success(tip.category),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            tip.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            tip.summary,
                            style: const TextStyle(
                              fontSize: 14.5,
                              color: AppColors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              'Action: ${tip.actionPoint}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.debtManagementSuggestions,
                  ),
                  child: const Text('View Debt Management Suggestions'),
                ),
              ],
            ),
    );
  }
}
