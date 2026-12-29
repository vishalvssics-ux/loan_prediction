import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class DebtManagementSuggestionsScreen extends StatelessWidget {
  const DebtManagementSuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<AppState>().debtSuggestions;

    return Scaffold(
      appBar: AppBar(title: const Text('Debt Management Suggestions')),
      body: items.isEmpty
          ? EmptyStateCard(
              icon: Icons.savings_outlined,
              title: 'No Debt Suggestions Yet',
              message:
                  'Debt management strategies from the backend API will appear here once added.',
              actionLabel: 'Open EMI Calculator',
              onAction: () =>
                  Navigator.pushNamed(context, AppRoutes.emiCalculator),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ...items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatusBadge.warning(item.category),
                          const SizedBox(height: 10),
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.summary,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Tip: ${item.actionPoint}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryContainer,
                              fontSize: 14.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.emiCalculator),
                  child: const Text('Open EMI Calculator'),
                ),
              ],
            ),
    );
  }
}
