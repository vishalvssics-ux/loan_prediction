import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../loan_prediction/domain/entities/prediction_result.dart';

class PredictionHistoryDetailsScreen extends StatelessWidget {
  const PredictionHistoryDetailsScreen({super.key, this.prediction});

  final PredictionResult? prediction;

  @override
  Widget build(BuildContext context) {
    final item = prediction ?? context.watch<AppState>().latestPrediction;

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Assessment Details')),
        body: const EmptyStateCard(
          icon: Icons.assignment_outlined,
          title: 'Assessment Not Found',
          message: 'No assessment record is available to display.',
        ),
      );
    }

    return EmeraldHeaderScaffold(
      title: 'Assessment ${item.id}',
      subtitle: 'Detailed AI prediction breakdown',
      actions: [
        IconButton(
          tooltip: 'Delete Record',
          icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
          onPressed: () async {
            await context.read<AppState>().deletePredictionRecord(item.id);
            if (!context.mounted) return;
            Navigator.pop(context);
          },
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionCard(
              child: Column(
                children: [
                  InfoRow(
                    label: 'Assessment Date',
                    value: AppFormatters.shortDate(item.createdAt),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Loan Amount',
                    value: AppFormatters.currency(item.loanAmount),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Tenure & Rate',
                    value:
                        '${item.tenureYears} yrs @ ${item.interestRate.toStringAsFixed(1)}%',
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Estimated Monthly EMI',
                    value: AppFormatters.currency(item.estimatedEmi),
                  ),
                  const Divider(),
                  InfoRow(
                    label: 'Approval Probability',
                    value: '${item.approvalProbability.toStringAsFixed(0)}%',
                    highlight: true,
                  ),
                  const Divider(),
                  InfoRow(label: 'Risk Band', value: item.riskBand),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Key Factors',
              style: TextStyle(
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            ...item.factors.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.title,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        f.description,
                        style: const TextStyle(
                          fontSize: 14.5,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
