import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = context.watch<AppState>().privacyPolicySections;

    return EmeraldHeaderScaffold(
      title: 'Privacy Policy',
      subtitle: 'How CrediLens AI protects your data',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data Collection & Security',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                ...sections.map(
                  (line) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text('• $line', style: const TextStyle(height: 1.5)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
