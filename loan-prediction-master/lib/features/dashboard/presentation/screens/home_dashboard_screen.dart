import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_routes.dart';
import '../../../../core/state/app_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../assessment_history/presentation/screens/prediction_history_screen.dart';
import '../../../emi_calculator/presentation/screens/emi_calculator_screen.dart';
import 'user_profile_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppState>().fetchDashboard();
      }
    });
  }

  void _onTabSelected(int index) {
    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
    }
    final state = context.read<AppState>();
    switch (index) {
      case 0:
        state.fetchDashboard();
        break;
      case 1:
        state.fetchEmiHistory();
        break;
      case 2:
        state.fetchPredictionHistory();
        break;
      case 3:
        state.fetchProfile();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _DashboardHomeTab(onSelectTab: _onTabSelected),
          const EmiCalculatorScreen(),
          const PredictionHistoryScreen(),
          const UserProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: AppColors.surfaceLowest,
        indicatorColor: AppColors.secondary,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate_rounded),
            label: 'EMI',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _DashboardHomeTab extends StatelessWidget {
  const _DashboardHomeTab({required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;
    final latest = state.latestPrediction;
    final unread = state.unreadNotificationCount;
    final firstName = user.fullName.trim().isNotEmpty
        ? user.fullName.trim().split(' ').first
        : 'User';

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.analytics_rounded, size: 22),
            SizedBox(width: 8),
            Text('CrediLens AI'),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.notifications),
              ),
              if (unread > 0)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: AppColors.successContainer,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => onSelectTab(3),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<AppState>().fetchDashboard(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $firstName',
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Your AI-powered personal loan readiness overview.',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'LATEST AI ELIGIBILITY',
                          style: TextStyle(
                            fontSize: 13,
                            letterSpacing: 0.9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary,
                          ),
                        ),
                        if (latest != null)
                          StatusBadge(
                            label: latest.isEligible
                                ? 'Eligible'
                                : 'Review Needed',
                            backgroundColor: latest.isEligible
                                ? AppColors.successContainer
                                : AppColors.warningContainer,
                            foregroundColor: latest.isEligible
                                ? AppColors.onSuccessContainer
                                : AppColors.warning,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      latest != null
                          ? '${latest.approvalProbability.toStringAsFixed(0)}% Approval Odds'
                          : 'No Assessment Yet',
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      latest != null
                          ? 'Loan: ${AppFormatters.currency(latest.loanAmount)} • Est. EMI: ${AppFormatters.currency(latest.estimatedEmi)}/mo'
                          : 'Complete your financial details and run an AI eligibility check.',
                      style: const TextStyle(
                        color: AppColors.secondary,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.secondary,
                              foregroundColor: AppColors.primary,
                              minimumSize: const Size(0, 46),
                            ),
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.personalDetails,
                            ),
                            child: const Text('New AI Check'),
                          ),
                        ),
                        if (latest != null) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(
                                  color: AppColors.secondary,
                                ),
                                minimumSize: const Size(0, 46),
                              ),
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.loanEligibilityResult,
                              ),
                              child: const Text('View Result'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Modules & Quick Actions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              ModuleNavTile(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Financial Information',
                subtitle:
                    'Personal, employment, income, loans, credit score & expenses',
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.personalDetails),
              ),
              const SizedBox(height: 10),
              ModuleNavTile(
                icon: Icons.request_quote_outlined,
                title: 'Loan Requirement Setup',
                subtitle: 'Select loan amount, tenure, interest rate & summary',
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.loanAmountSelection),
              ),
              const SizedBox(height: 10),
              ModuleNavTile(
                icon: Icons.auto_awesome_outlined,
                title: 'AI Eligibility Prediction',
                subtitle:
                    'Confirm details, run AI model, inspect factors & tips',
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.predictionConfirmation,
                ),
              ),
              const SizedBox(height: 10),
              ModuleNavTile(
                icon: Icons.calculate_outlined,
                title: 'EMI Calculator & Affordability',
                subtitle:
                    'Calculate monthly EMI & Debt-to-Income affordability',
                onTap: () => onSelectTab(1),
              ),
              const SizedBox(height: 10),
              ModuleNavTile(
                icon: Icons.history_rounded,
                title: 'Assessment History',
                subtitle:
                    '${state.assessmentHistory.length} past AI eligibility predictions',
                onTap: () => onSelectTab(2),
              ),
              const SizedBox(height: 10),
              ModuleNavTile(
                icon: Icons.folder_copy_outlined,
                title: 'Document Management',
                subtitle: '${state.documents.length} KYC & income documents',
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.uploadedDocuments),
              ),
              const SizedBox(height: 10),
              ModuleNavTile(
                icon: Icons.lightbulb_outline_rounded,
                title: 'Financial Guidance',
                subtitle: 'Financial tips & debt management suggestions',
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.financialTips),
              ),
              const SizedBox(height: 10),
              ModuleNavTile(
                icon: Icons.settings_outlined,
                title: 'Account & Settings',
                subtitle: 'Security, password, policies, support & logout',
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.accountSettings),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
