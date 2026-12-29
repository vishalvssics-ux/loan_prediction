import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class PredictionExplanationScreen extends StatelessWidget {
  const PredictionExplanationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final result = context.watch<AppState>().latestPrediction;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Prediction Explanation')),
        body: const EmptyStateCard(
          icon: Icons.insights_outlined,
          title: 'No Explanation Available',
          message: 'Run an AI eligibility prediction first to view factors.',
        ),
      );
    }

    return EmeraldHeaderScaffold(
      title: 'Prediction Explanation',
      subtitle: 'Explainable AI factor weights & insights',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Explainable AI Breakdown',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Key factors contributing to your ${result.approvalProbability.toStringAsFixed(0)}% score:',
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            ...result.factors.map(
              (factor) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              factor.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15.5,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          factor.isPositive
                              ? StatusBadge.success(factor.impact)
                              : StatusBadge.error(factor.impact),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        factor.description,
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 14.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.financialImprovementSuggestions,
              ),
              child: const Text('See Improvement Suggestions'),
            ),
          ],
        ),
      ),
    );
  }
}
