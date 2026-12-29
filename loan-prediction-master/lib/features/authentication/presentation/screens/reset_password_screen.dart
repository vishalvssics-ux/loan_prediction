import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPassController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _newPassController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    if (!_formKey.currentState!.validate()) return;
    final appState = context.read<AppState>();
    final ok = await appState.resetPassword(_newPassController.text);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(appState.lastError ?? 'Could not reset password'),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password updated! Please sign in.')),
    );
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AppState>().isLoading;

    return EmeraldHeaderScaffold(
      title: 'Reset Password',
      subtitle: 'Set a strong new password for your account',
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Set a New Password',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Choose a strong password to secure your financial profile.',
                style: TextStyle(color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              LabeledField(
                label: 'New Password',
                controller: _newPassController,
                hint: 'Minimum 6 characters',
                icon: Icons.lock_reset_rounded,
                obscureText: true,
                validator: (v) => (v == null || v.length < 6)
                    ? 'Enter at least 6 characters'
                    : null,
              ),
              const SizedBox(height: 16),
              LabeledField(
                label: 'Confirm Password',
                controller: _confirmController,
                hint: 'Re-enter new password',
                icon: Icons.lock_outline_rounded,
                obscureText: true,
                validator: (v) => v != _newPassController.text
                    ? 'Passwords do not match'
                    : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: isLoading ? null : _reset,
                child: const Text('Update Password'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
