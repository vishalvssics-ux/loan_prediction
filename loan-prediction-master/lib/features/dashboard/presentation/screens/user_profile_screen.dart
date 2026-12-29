import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  String _formatCustomerId(String rawId) {
    if (rawId.isEmpty) return 'Not set';
    if (rawId.length <= 10) return rawId.toUpperCase();
    return 'CL-${rawId.substring(rawId.length - 8).toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;
    final creditScore =
        state.profileCreditScore ?? state.financialProfile.creditScore;
    final displayName =
        user.fullName.trim().isNotEmpty ? user.fullName.trim() : 'User';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        onRefresh: () => context.read<AppState>().fetchProfile(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 110),
          child: Column(
            children: [
              // Curved Deep Emerald Profile Hero Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 62),
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      // Top Bar Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Profile',
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Row(
                            children: [
                              _HeaderIconButton(
                                icon: Icons.edit_outlined,
                                tooltip: 'Edit Profile',
                                isLime: true,
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.editProfile,
                                ),
                              ),
                              const SizedBox(width: 10),
                              _HeaderIconButton(
                                icon: Icons.settings_outlined,
                                tooltip: 'Settings',
                                isLime: false,
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.accountSettings,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      // Avatar with subtle lime ring
                      Container(
                        padding: const EdgeInsets.all(3.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.limeAccent,
                            width: 2.5,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 36,
                          backgroundColor: AppColors.secondary,
                          child: Text(
                            displayName[0].toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email.isNotEmpty ? user.email : 'Not set',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      if (user.kycStatus.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.limeAccent.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.limeAccent.withValues(
                                alpha: 0.65,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 15,
                                color: AppColors.limeAccent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'KYC ${user.kycStatus}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.limeAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      // 3-Stat Glass Summary Strip
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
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
                              child: _ProfileStatItem(
                                value: creditScore > 0 ? '$creditScore' : '--',
                                label: 'Credit Score',
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 30,
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            Expanded(
                              child: _ProfileStatItem(
                                value: '${state.assessmentHistory.length}',
                                label: 'Assessments',
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 30,
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            Expanded(
                              child: _ProfileStatItem(
                                value: '${state.documents.length}',
                                label: 'Documents',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Overlapping White Personal Details Card
              Transform.translate(
                offset: const Offset(0, -34),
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
                          'Account Information',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _ProfileDetailRow(
                          icon: Icons.badge_outlined,
                          label: 'Customer ID',
                          value: _formatCustomerId(user.id),
                        ),
                        _softDivider(),
                        _ProfileDetailRow(
                          icon: Icons.phone_outlined,
                          label: 'Phone Number',
                          value:
                              user.phone.isNotEmpty ? user.phone : 'Not set',
                        ),
                        _softDivider(),
                        _ProfileDetailRow(
                          icon: Icons.location_city_outlined,
                          label: 'City',
                          value: user.city.isNotEmpty ? user.city : 'Not set',
                        ),
                        _softDivider(),
                        _ProfileDetailRow(
                          icon: Icons.credit_card_outlined,
                          label: 'PAN Number',
                          value: user.panNumber.isNotEmpty
                              ? user.panNumber
                              : 'Not set',
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Quick Actions Menu Card
              Transform.translate(
                offset: const Offset(0, -18),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLowest,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _ProfileMenuTile(
                          icon: Icons.edit_outlined,
                          title: 'Edit Profile',
                          subtitle: 'Update name, phone, city & PAN',
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.editProfile,
                          ),
                        ),
                        _softDivider(),
                        _ProfileMenuTile(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'Financial Profile',
                          subtitle: 'Income, employment & credit details',
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.personalDetails,
                          ),
                        ),
                        _softDivider(),
                        _ProfileMenuTile(
                          icon: Icons.folder_copy_outlined,
                          title: 'My Documents',
                          subtitle: 'Manage KYC & income proofs',
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.uploadedDocuments,
                          ),
                        ),
                        _softDivider(),
                        _ProfileMenuTile(
                          icon: Icons.settings_outlined,
                          title: 'Account Settings',
                          subtitle: 'Password, alerts & privacy',
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.accountSettings,
                          ),
                        ),
                        _softDivider(),
                        _ProfileMenuTile(
                          icon: Icons.logout_rounded,
                          title: 'Logout',
                          subtitle: 'Sign out of your account',
                          isDestructive: true,
                          onTap: () => Navigator.pushNamed(
                            context,
                            AppRoutes.logoutConfirmation,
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

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.isLime,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool isLime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isLime
                ? AppColors.limeAccent
                : Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            size: 20,
            color: isLime ? AppColors.onLimeAccent : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _ProfileStatItem extends StatelessWidget {
  const _ProfileStatItem({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  const _ProfileDetailRow({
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

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isDestructive ? AppColors.errorContainer : AppColors.secondary;
    final fgColor =
        isDestructive ? AppColors.onErrorContainer : AppColors.onSecondary;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 21, color: fgColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: isDestructive
                          ? AppColors.error
                          : AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDestructive ? AppColors.error : AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
