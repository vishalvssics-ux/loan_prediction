import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';

class LoanEligibilityResultScreen extends StatelessWidget {
  const LoanEligibilityResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final result = context.watch<AppState>().latestPrediction;

    if (result == null) {
      return EmeraldHeaderScaffold(
        title: 'Loan Eligibility Result',
        subtitle: 'AI approval odds & risk assessment summary',
        body: EmptyStateCard(
          icon: Icons.auto_awesome_outlined,
          title: 'No Prediction Result Yet',
          message:
              'Submit your financial details and loan requirement to run an AI eligibility check.',
          actionLabel: 'Start AI Prediction',
          onAction: () => Navigator.pushReplacementNamed(
            context,
            AppRoutes.predictionConfirmation,
          ),
        ),
      );
    }

    final double probFraction =
        (result.approvalProbability / 100).clamp(0.0, 1.0);
    final bool eligible = result.isEligible;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          children: [
            // Curved Deep Emerald Hero Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 58),
              decoration: BoxDecoration(
                gradient: eligible
                    ? AppColors.primaryGradient
                    : const LinearGradient(
                        colors: [Color(0xFF5C1118), Color(0xFF8B1E24)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // Top Bar Row
                    Row(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.maybePop(context),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Eligibility Result',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            result.id,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Circular Approval Probability Gauge
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 120,
                            height: 120,
                            child: CircularProgressIndicator(
                              value: probFraction,
                              strokeWidth: 9,
                              strokeCap: StrokeCap.round,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.16),
                              color: eligible
                                  ? AppColors.limeAccent
                                  : const Color(0xFFFFB4AB),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${result.approvalProbability.toStringAsFixed(0)}%',
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Approval',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      eligible
                          ? 'High Eligibility Predicted'
                          : 'Low Eligibility Predicted',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: (eligible
                                ? AppColors.limeAccent
                                : const Color(0xFFFFB4AB))
                            .withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (eligible
                                  ? AppColors.limeAccent
                                  : const Color(0xFFFFB4AB))
                              .withValues(alpha: 0.65),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            eligible
                                ? Icons.verified_rounded
                                : Icons.info_outline_rounded,
                            size: 15,
                            color: eligible
                                ? AppColors.limeAccent
                                : const Color(0xFFFFDAD6),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            result.riskBand,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: eligible
                                  ? AppColors.limeAccent
                                  : const Color(0xFFFFDAD6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 2-Metric Glass Strip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  AppFormatters.currency(result.loanAmount),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Requested Loan',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 30,
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  '${AppFormatters.currency(result.estimatedEmi)}/mo',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.limeAccent,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Estimated EMI',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.white.withValues(alpha: 0.78),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Overlapping White Breakdown Card
            Transform.translate(
              offset: const Offset(0, -32),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLowest,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Assessment Breakdown',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _ResultMetricRow(
                        icon: Icons.tag_rounded,
                        label: 'Assessment ID',
                        value: result.id,
                      ),
                      _softDivider(),
                      _ResultMetricRow(
                        icon: Icons.schedule_rounded,
                        label: 'Tenure & Rate',
                        value:
                            '${result.tenureYears} yrs @ ${result.interestRate.toStringAsFixed(1)}%',
                      ),
                      _softDivider(),
                      _ResultMetricRow(
                        icon: Icons.pie_chart_outline_rounded,
                        label: 'Debt-to-Income Ratio',
                        value: AppFormatters.percent(result.dtiRatio),
                      ),
                      _softDivider(),
                      _ResultMetricRow(
                        icon: Icons.speed_rounded,
                        label: 'Credit Score Used',
                        value: '${result.creditScore} / 900',
                      ),
                      _softDivider(),
                      _ResultMetricRow(
                        icon: Icons.shield_outlined,
                        label: 'Risk Band',
                        value: result.riskBand,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Action Buttons
            Transform.translate(
              offset: const Offset(0, -14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    // Primary Lime CTA Pill Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.limeAccent,
                          foregroundColor: AppColors.onLimeAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.predictionExplanation,
                        ),
                        icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                        label: const Text('View AI Prediction Explanation'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.financialImprovementSuggestions,
                        ),
                        icon: const Icon(
                          Icons.tips_and_updates_outlined,
                          size: 20,
                        ),
                        label: const Text('Financial Improvement Suggestions'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.homeDashboard,
                        (_) => false,
                      ),
                      icon: const Icon(Icons.home_outlined, size: 20),
                      label: const Text('Back to Home Dashboard'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _softDivider() {
    return Divider(
      height: 16,
      thickness: 1,
      color: AppColors.outlineVariant.withValues(alpha: 0.5),
    );
  }
}

class _ResultMetricRow extends StatelessWidget {
  const _ResultMetricRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.secondary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: AppColors.onSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}
