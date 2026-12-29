import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';

class AiPredictionProcessingScreen extends StatefulWidget {
  const AiPredictionProcessingScreen({super.key});

  @override
  State<AiPredictionProcessingScreen> createState() =>
      _AiPredictionProcessingScreenState();
}

class _AiPredictionProcessingScreenState
    extends State<AiPredictionProcessingScreen> {
  int _stage = 0;
  Timer? _timer;

  static const _stages = [
    'Validating income & employment stability...',
    'Evaluating credit score & utilization ratio...',
    'Simulating Debt-to-Income stress scenarios...',
    'Generating explainable AI eligibility report...',
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 550), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_stage < _stages.length - 1) {
        setState(() => _stage++);
      } else {
        timer.cancel();
        final appState = context.read<AppState>();
        final result = await appState.runAiPrediction();
        if (!mounted) return;
        if (result == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                appState.lastError ?? 'Failed to run AI prediction',
              ),
            ),
          );
          Navigator.pop(context);
          return;
        }
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.loanEligibilityResult,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.verticalGradient),
        child: SafeArea(
          child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(
                  width: 72,
                  height: 72,
                  child: CircularProgressIndicator(
                    strokeWidth: 5,
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'AI Model Analyzing...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _stages[_stage],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.secondary,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
