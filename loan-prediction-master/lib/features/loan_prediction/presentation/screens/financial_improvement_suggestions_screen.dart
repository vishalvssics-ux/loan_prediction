import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class FinancialImprovementSuggestionsScreen extends StatelessWidget {
  const FinancialImprovementSuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final result = context.watch<AppState>().latestPrediction;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Improvement Suggestions')),
        body: const EmptyStateCard(
          icon: Icons.tips_and_updates_outlined,
          title: 'No Suggestions Yet',
          message:
              'Complete an AI eligibility prediction to receive tailored improvement steps.',
        ),
      );
    }

    return EmeraldHeaderScaffold(
      title: 'Improvement Suggestions',
      subtitle: 'Personalized actions to boost approval odds',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Boost Your Loan Eligibility',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Personalized recommendations generated from your assessment:',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            ...result.suggestions.asMap().entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SectionCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: AppColors.secondary,
                        child: Text(
                          '${entry.key + 1}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.45,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.debtManagementSuggestions,
              ),
              child: const Text('Explore Debt Management Guide'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.documentUpload),
              child: const Text('Upload Supporting Documents'),
            ),
          ],
        ),
      ),
    );
  }
}
