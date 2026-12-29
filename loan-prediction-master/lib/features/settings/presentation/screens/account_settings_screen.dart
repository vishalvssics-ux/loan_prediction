import 'package:flutter/material.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/widgets/common_widgets.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final settings = state.settings;

    return EmeraldHeaderScaffold(
      title: 'Account Settings',
      subtitle: 'Preferences, security, policies & support',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SectionCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Push Notifications'),
                  subtitle: const Text('Eligibility alerts & credit updates'),
                  value: settings.pushNotifications,
                  onChanged: (v) => state.updateSettings(
                    settings.copyWith(pushNotifications: v),
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Email Alerts'),
                  subtitle: const Text('Monthly reports and summaries'),
                  value: settings.emailAlerts,
                  onChanged: (v) => state.updateSettings(
                    settings.copyWith(emailAlerts: v),
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Biometric Login'),
                  subtitle: const Text('Unlock app with fingerprint / Face ID'),
                  value: settings.biometricLogin,
                  onChanged: (v) => state.updateSettings(
                    settings.copyWith(biometricLogin: v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ModuleNavTile(
            icon: Icons.lock_outline_rounded,
            title: 'Change Password',
            subtitle: 'Update your login password',
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.changePassword),
          ),
          const SizedBox(height: 10),
          ModuleNavTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            subtitle: 'How we protect your financial data',
            onTap: () => Navigator.pushNamed(context, AppRoutes.privacyPolicy),
          ),
          const SizedBox(height: 10),
          ModuleNavTile(
            icon: Icons.gavel_outlined,
            title: 'Terms and Conditions',
            subtitle: 'Usage terms and AI disclaimer',
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.termsAndConditions),
          ),
          const SizedBox(height: 10),
          ModuleNavTile(
            icon: Icons.help_outline_rounded,
            title: 'Help and Support',
            subtitle: 'FAQs and customer support contact',
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.helpAndSupport),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.logoutConfirmation),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
