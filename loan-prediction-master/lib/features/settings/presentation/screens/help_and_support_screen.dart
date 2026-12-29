import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class HelpAndSupportScreen extends StatelessWidget {
  const HelpAndSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return EmeraldHeaderScaffold(
      title: 'Help and Support',
      subtitle: 'FAQs, helpline & support requests',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Frequently Asked Questions',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Q: Does checking eligibility affect my credit score?\n'
                  'A: No. CrediLens AI runs a soft simulation that has zero impact on your CIBIL score.',
                  style: TextStyle(fontSize: 15, height: 1.5),
                ),
                Divider(height: 24),
                Text(
                  'Q: How can I improve my approval probability?\n'
                  'A: Lower your Debt-to-Income ratio below 40% and maintain credit utilization under 30%.',
                  style: TextStyle(fontSize: 15, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionCard(
            child: Column(
              children: [
                InfoRow(label: 'Support Email', value: 'support@credilens.ai'),
                Divider(),
                InfoRow(label: 'Helpline', value: '1800-120-4500'),
                Divider(),
                InfoRow(label: 'Working Hours', value: 'Mon–Sat, 9 AM–7 PM'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () async {
              final appState = context.read<AppState>();
              final ticketNo = await appState.createSupportTicket(
                subject: 'Loan Eligibility Assistance',
                message:
                    'Requesting guidance on my personal loan eligibility report.',
              );
              if (!context.mounted) return;
              if (ticketNo == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      appState.lastError ?? 'Failed to create support ticket',
                    ),
                  ),
                );
                return;
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Support ticket #$ticketNo created.')),
              );
            },
            icon: const Icon(Icons.support_agent_rounded),
            label: const Text('Raise Support Request'),
          ),
        ],
      ),
    );
  }
}
