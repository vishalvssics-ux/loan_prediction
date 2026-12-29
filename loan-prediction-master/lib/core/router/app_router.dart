import 'package:flutter/material.dart';

import '../../features/assessment_history/presentation/screens/prediction_history_details_screen.dart';
import '../../features/assessment_history/presentation/screens/prediction_history_screen.dart';
import '../../features/authentication/presentation/screens/forgot_password_screen.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/onboarding_screen.dart';
import '../../features/authentication/presentation/screens/otp_verification_screen.dart';
import '../../features/authentication/presentation/screens/registration_screen.dart';
import '../../features/authentication/presentation/screens/reset_password_screen.dart';
import '../../features/authentication/presentation/screens/splash_screen.dart';
import '../../features/dashboard/presentation/screens/edit_profile_screen.dart';
import '../../features/dashboard/presentation/screens/home_dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/notification_screen.dart';
import '../../features/dashboard/presentation/screens/user_profile_screen.dart';
import '../../features/document_management/domain/entities/loan_document.dart';
import '../../features/document_management/presentation/screens/document_preview_screen.dart';
import '../../features/document_management/presentation/screens/document_upload_screen.dart';
import '../../features/document_management/presentation/screens/uploaded_documents_screen.dart';
import '../../features/emi_calculator/presentation/screens/emi_calculation_result_screen.dart';
import '../../features/emi_calculator/presentation/screens/emi_calculator_screen.dart';
import '../../features/emi_calculator/presentation/screens/loan_affordability_analysis_screen.dart';
import '../../features/financial_guidance/presentation/screens/debt_management_suggestions_screen.dart';
import '../../features/financial_guidance/presentation/screens/financial_tips_screen.dart';
import '../../features/financial_info/presentation/screens/credit_score_details_screen.dart';
import '../../features/financial_info/presentation/screens/employment_details_screen.dart';
import '../../features/financial_info/presentation/screens/existing_loan_details_screen.dart';
import '../../features/financial_info/presentation/screens/monthly_expenses_screen.dart';
import '../../features/financial_info/presentation/screens/monthly_income_details_screen.dart';
import '../../features/financial_info/presentation/screens/personal_details_screen.dart';
import '../../features/loan_prediction/domain/entities/prediction_result.dart';
import '../../features/loan_prediction/presentation/screens/ai_prediction_processing_screen.dart';
import '../../features/loan_prediction/presentation/screens/financial_improvement_suggestions_screen.dart';
import '../../features/loan_prediction/presentation/screens/loan_eligibility_result_screen.dart';
import '../../features/loan_prediction/presentation/screens/prediction_confirmation_screen.dart';
import '../../features/loan_prediction/presentation/screens/prediction_explanation_screen.dart';
import '../../features/loan_requirement/presentation/screens/interest_rate_selection_screen.dart';
import '../../features/loan_requirement/presentation/screens/loan_amount_selection_screen.dart';
import '../../features/loan_requirement/presentation/screens/loan_requirement_summary_screen.dart';
import '../../features/loan_requirement/presentation/screens/loan_tenure_selection_screen.dart';
import '../../features/settings/presentation/screens/account_settings_screen.dart';
import '../../features/settings/presentation/screens/change_password_screen.dart';
import '../../features/settings/presentation/screens/help_and_support_screen.dart';
import '../../features/settings/presentation/screens/logout_confirmation_screen.dart';
import '../../features/settings/presentation/screens/privacy_policy_screen.dart';
import '../../features/settings/presentation/screens/terms_and_conditions_screen.dart';
import '../constants/app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      // 1. Authentication Module
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.onboarding => const OnboardingScreen(),
      AppRoutes.login => const LoginScreen(),
      AppRoutes.registration => const RegistrationScreen(),
      AppRoutes.forgotPassword => const ForgotPasswordScreen(),
      AppRoutes.otpVerification => const OtpVerificationScreen(),
      AppRoutes.resetPassword => const ResetPasswordScreen(),

      // 2. User Dashboard Module
      AppRoutes.homeDashboard => const HomeDashboardScreen(),
      AppRoutes.userProfile => const UserProfileScreen(),
      AppRoutes.editProfile => const EditProfileScreen(),
      AppRoutes.notifications => const NotificationScreen(),

      // 3. Financial Information Module
      AppRoutes.personalDetails => const PersonalDetailsScreen(),
      AppRoutes.employmentDetails => const EmploymentDetailsScreen(),
      AppRoutes.monthlyIncomeDetails => const MonthlyIncomeDetailsScreen(),
      AppRoutes.existingLoanDetails => const ExistingLoanDetailsScreen(),
      AppRoutes.creditScoreDetails => const CreditScoreDetailsScreen(),
      AppRoutes.monthlyExpenses => const MonthlyExpensesScreen(),

      // 4. Loan Requirement Module
      AppRoutes.loanAmountSelection => const LoanAmountSelectionScreen(),
      AppRoutes.loanTenureSelection => const LoanTenureSelectionScreen(),
      AppRoutes.interestRateSelection => const InterestRateSelectionScreen(),
      AppRoutes.loanRequirementSummary => const LoanRequirementSummaryScreen(),

      // 5. AI Loan Eligibility Prediction Module
      AppRoutes.predictionConfirmation => const PredictionConfirmationScreen(),
      AppRoutes.aiPredictionProcessing => const AiPredictionProcessingScreen(),
      AppRoutes.loanEligibilityResult => const LoanEligibilityResultScreen(),
      AppRoutes.predictionExplanation => const PredictionExplanationScreen(),
      AppRoutes.financialImprovementSuggestions =>
        const FinancialImprovementSuggestionsScreen(),

      // 6. EMI Calculator Module
      AppRoutes.emiCalculator => const EmiCalculatorScreen(),
      AppRoutes.emiCalculationResult => const EmiCalculationResultScreen(),
      AppRoutes.loanAffordabilityAnalysis =>
        const LoanAffordabilityAnalysisScreen(),

      // 7. Assessment History Module
      AppRoutes.predictionHistory => const PredictionHistoryScreen(),
      AppRoutes.predictionHistoryDetails => PredictionHistoryDetailsScreen(
        prediction: settings.arguments is PredictionResult
            ? settings.arguments as PredictionResult
            : null,
      ),

      // 8. Document Management Module
      AppRoutes.documentUpload => const DocumentUploadScreen(),
      AppRoutes.uploadedDocuments => const UploadedDocumentsScreen(),
      AppRoutes.documentPreview => DocumentPreviewScreen(
        document: settings.arguments is LoanDocument
            ? settings.arguments as LoanDocument
            : null,
      ),

      // 9. Financial Guidance Module
      AppRoutes.financialTips => const FinancialTipsScreen(),
      AppRoutes.debtManagementSuggestions =>
        const DebtManagementSuggestionsScreen(),

      // 10. Settings Module
      AppRoutes.accountSettings => const AccountSettingsScreen(),
      AppRoutes.changePassword => const ChangePasswordScreen(),
      AppRoutes.privacyPolicy => const PrivacyPolicyScreen(),
      AppRoutes.termsAndConditions => const TermsAndConditionsScreen(),
      AppRoutes.helpAndSupport => const HelpAndSupportScreen(),
      AppRoutes.logoutConfirmation => const LogoutConfirmationScreen(),

      _ => const SplashScreen(),
    };

    return MaterialPageRoute<dynamic>(
      builder: (_) => page,
      settings: settings,
    );
  }
}
