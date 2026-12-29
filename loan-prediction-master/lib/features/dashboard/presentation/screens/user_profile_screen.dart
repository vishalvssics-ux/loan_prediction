import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_widgets.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;
    final creditScore =
        state.profileCreditScore ?? state.financialProfile.creditScore;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.editProfile),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<AppState>().fetchProfile(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              SectionCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        user.fullName.trim().isNotEmpty
                            ? user.fullName.trim()[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName.isNotEmpty
                                ? user.fullName
                                : 'Not set',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            user.email.isNotEmpty ? user.email : 'Not set',
                            style: const TextStyle(
                              color: AppColors.onSurfaceVariant,
                              fontSize: 14.5,
                            ),
                          ),
                          if (user.kycStatus.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            user.kycStatus == 'Verified'
                                ? StatusBadge.success(
                                    'KYC ${user.kycStatus}',
                                    icon: Icons.verified_outlined,
                                  )
                                : StatusBadge.warning(
                                    'KYC ${user.kycStatus}',
                                    icon: Icons.pending_outlined,
                                  ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionCard(
                child: Column(
                  children: [
                    InfoRow(
                      label: 'Customer ID',
                      value: user.id.isNotEmpty ? user.id : 'Not set',
                    ),
                    const Divider(),
                    InfoRow(
                      label: 'Phone',
                      value: user.phone.isNotEmpty ? user.phone : 'Not set',
                    ),
                    const Divider(),
                    InfoRow(
                      label: 'City',
                      value: user.city.isNotEmpty ? user.city : 'Not set',
                    ),
                    const Divider(),
                    InfoRow(
                      label: 'PAN Number',
                      value:
                          user.panNumber.isNotEmpty ? user.panNumber : 'Not set',
                    ),
                    const Divider(),
                    InfoRow(
                      label: 'Credit Score',
                      value: creditScore > 0 ? '$creditScore / 900' : 'Not set',
                      highlight: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.editProfile),
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit Profile'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.accountSettings),
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Account Settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
