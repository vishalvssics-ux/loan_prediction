class AppRoutes {
  AppRoutes._();

  // 1. Authentication Module
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String registration = '/registration';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';
  static const String resetPassword = '/reset-password';

  // 2. User Dashboard Module
  static const String homeDashboard = '/dashboard';
  static const String userProfile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String notifications = '/notifications';

  // 3. Financial Information Module
  static const String personalDetails = '/financial/personal-details';
  static const String employmentDetails = '/financial/employment-details';
  static const String monthlyIncomeDetails = '/financial/monthly-income';
  static const String existingLoanDetails = '/financial/existing-loans';
  static const String creditScoreDetails = '/financial/credit-score';
  static const String monthlyExpenses = '/financial/monthly-expenses';

  // 4. Loan Requirement Module
  static const String loanAmountSelection = '/loan/amount';
  static const String loanTenureSelection = '/loan/tenure';
  static const String interestRateSelection = '/loan/interest-rate';
  static const String loanRequirementSummary = '/loan/summary';

  // 5. AI Loan Eligibility Prediction Module
  static const String predictionConfirmation = '/prediction/confirm';
  static const String aiPredictionProcessing = '/prediction/processing';
  static const String loanEligibilityResult = '/prediction/result';
  static const String predictionExplanation = '/prediction/explanation';
  static const String financialImprovementSuggestions =
      '/prediction/improvements';

  // 6. EMI Calculator Module
  static const String emiCalculator = '/emi/calculator';
  static const String emiCalculationResult = '/emi/result';
  static const String loanAffordabilityAnalysis = '/emi/affordability';

  // 7. Assessment History Module
  static const String predictionHistory = '/history';
  static const String predictionHistoryDetails = '/history/details';

  // 8. Document Management Module
  static const String documentUpload = '/documents/upload';
  static const String uploadedDocuments = '/documents';
  static const String documentPreview = '/documents/preview';

  // 9. Financial Guidance Module
  static const String financialTips = '/guidance/tips';
  static const String debtManagementSuggestions = '/guidance/debt-management';

  // 10. Settings Module
  static const String accountSettings = '/settings';
  static const String changePassword = '/settings/change-password';
  static const String privacyPolicy = '/settings/privacy-policy';
  static const String termsAndConditions = '/settings/terms';
  static const String helpAndSupport = '/settings/help';
  static const String logoutConfirmation = '/settings/logout';
}
