import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/authentication/domain/entities/auth_user.dart';
import '../../features/dashboard/domain/entities/app_notification.dart';
import '../../features/document_management/domain/entities/loan_document.dart';
import '../../features/emi_calculator/domain/entities/emi_summary.dart';
import '../../features/financial_guidance/domain/entities/guidance_article.dart';
import '../../features/financial_info/domain/entities/financial_profile.dart';
import '../../features/loan_prediction/domain/entities/prediction_result.dart';
import '../../features/loan_requirement/domain/entities/loan_requirement.dart';
import '../../features/settings/domain/entities/user_settings.dart';
import '../network/api_client.dart';

class AppState extends ChangeNotifier {
  AppState({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  AuthUser _user = const AuthUser(
    id: '',
    fullName: '',
    email: '',
    phone: '',
    city: '',
    panNumber: '',
  );
  bool _isAuthenticated = false;
  bool _hasSeenOnboarding = false;
  bool _isLoading = false;
  String? _lastError;
  String _recoveryEmail = '';
  String? _lastDevOtp;

  List<AppNotification> _notifications = [];
  FinancialProfile _financialProfile = const FinancialProfile(
    age: 0,
    maritalStatus: 'Single',
    dependents: 0,
    education: 'Graduate',
    employmentType: 'Salaried',
    employerName: '',
    yearsOfExperience: 0,
    monthlySalary: 0,
    otherMonthlyIncome: 0,
    hasExistingLoans: false,
    existingLoanCount: 0,
    existingMonthlyEmi: 0,
    creditScore: 300,
    creditUtilizationPercent: 0,
    missedPaymentsLastYear: 0,
    housingExpense: 0,
    livingExpense: 0,
    otherExpenses: 0,
  );
  LoanRequirement _loanRequirement = const LoanRequirement(
    loanAmount: 50000,
    tenureYears: 1,
    annualInterestRate: 8.0,
    purpose: 'Debt Consolidation',
  );
  PredictionResult? _latestPrediction;
  EmiSummary? _latestEmi;
  List<EmiSummary> _emiHistory = [];
  List<PredictionResult> _history = [];
  List<LoanDocument> _documents = [];
  List<GuidanceArticle> _financialTips = [];
  List<GuidanceArticle> _debtSuggestions = [];
  UserSettings _settings = const UserSettings();
  List<String> _privacyPolicySections = [];
  List<String> _termsSections = [];
  int? _profileCreditScore;
  bool _isTabLoading = false;

  AuthUser get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isLoading => _isLoading;
  bool get isTabLoading => _isTabLoading;
  String? get lastError => _lastError;
  String? get authToken => _api.authToken;
  String get recoveryEmail => _recoveryEmail;
  String? get lastDevOtp => _lastDevOtp;
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;
  FinancialProfile get financialProfile => _financialProfile;
  LoanRequirement get loanRequirement => _loanRequirement;
  PredictionResult? get latestPrediction => _latestPrediction;
  EmiSummary? get latestEmi => _latestEmi;
  List<EmiSummary> get emiHistory => List.unmodifiable(_emiHistory);
  List<PredictionResult> get assessmentHistory => List.unmodifiable(_history);
  List<LoanDocument> get documents => List.unmodifiable(_documents);
  List<GuidanceArticle> get financialTips => List.unmodifiable(_financialTips);
  List<GuidanceArticle> get debtSuggestions =>
      List.unmodifiable(_debtSuggestions);
  UserSettings get settings => _settings;
  List<String> get privacyPolicySections =>
      List.unmodifiable(_privacyPolicySections);
  List<String> get termsSections => List.unmodifiable(_termsSections);
  int? get profileCreditScore => _profileCreditScore;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _errorMessage(Object error) {
    if (error is ApiException) return error.message;
    return 'Unable to connect to server. Please check that the backend is running.';
  }

  static const String _tokenKey = 'credilens_auth_token';
  static const String _onboardingKey = 'credilens_seen_onboarding';

  Future<void> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hasSeenOnboarding = prefs.getBool(_onboardingKey) ?? false;
      final savedToken = prefs.getString(_tokenKey);
      if (savedToken != null && savedToken.isNotEmpty) {
        _api.setAuthToken(savedToken);
        _isAuthenticated = true;
        notifyListeners();
        await fetchDashboard();
      }
    } catch (_) {
      // Ignore storage read errors (e.g. in unit tests without plugin setup)
    }
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingKey, true);
    } catch (_) {}
  }

  Future<void> _saveSessionToken(String? token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingKey, true);
      if (token != null && token.isNotEmpty) {
        await prefs.setString(_tokenKey, token);
      } else {
        await prefs.remove(_tokenKey);
      }
    } catch (_) {}
  }

  // -------------------- 1. AUTHENTICATION --------------------

  Future<bool> login(String email, String password) async {
    _lastError = null;
    _setLoading(true);
    try {
      final res = await _api.post(
        '/auth/login',
        body: {'email': email.trim(), 'password': password},
      );
      final data = res['data'] as Map<String, dynamic>;
      final token = data['token'] as String?;
      _api.setAuthToken(token);
      _user = _parseUser(data['user'] as Map<String, dynamic>);
      _isAuthenticated = true;
      _hasSeenOnboarding = true;
      await _saveSessionToken(token);
      await syncAllFromBackend();
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _lastError = null;
    _setLoading(true);
    try {
      final res = await _api.post(
        '/auth/register',
        body: {
          'fullName': fullName.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'password': password,
        },
      );
      final data = res['data'] as Map<String, dynamic>;
      final token = data['token'] as String?;
      _api.setAuthToken(token);
      _user = _parseUser(data['user'] as Map<String, dynamic>);
      _isAuthenticated = true;
      _hasSeenOnboarding = true;
      await _saveSessionToken(token);
      await syncAllFromBackend();
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> requestPasswordOtp(String email) async {
    _lastError = null;
    _recoveryEmail = email.trim();
    _setLoading(true);
    try {
      final res = await _api.post(
        '/auth/forgot-password',
        body: {'email': _recoveryEmail},
      );
      final data = res['data'] as Map<String, dynamic>?;
      _lastDevOtp = data?['devOtp'] as String?;
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyOtp(String otp) async {
    _lastError = null;
    _setLoading(true);
    try {
      await _api.post(
        '/auth/verify-otp',
        body: {'email': _recoveryEmail, 'otp': otp.trim()},
      );
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> resetPassword(String newPassword) async {
    _lastError = null;
    _setLoading(true);
    try {
      await _api.post(
        '/auth/reset-password',
        body: {'email': _recoveryEmail, 'newPassword': newPassword},
      );
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      if (_api.authToken != null) {
        await _api.post('/auth/logout');
      }
    } catch (_) {}
    _api.setAuthToken(null);
    await _saveSessionToken(null);
    _isAuthenticated = false;
    _user = const AuthUser(
      id: '',
      fullName: '',
      email: '',
      phone: '',
      city: '',
      panNumber: '',
    );
    _notifications = [];
    _history = [];
    _documents = [];
    _emiHistory = [];
    _latestPrediction = null;
    _latestEmi = null;
    _profileCreditScore = null;
    notifyListeners();
  }

  // -------------------- TAB API FETCHERS (HOME / EMI / HISTORY / PROFILE) --------------------

  Future<void> fetchDashboard() async {
    if (_api.authToken == null) return;
    _isTabLoading = true;
    _lastError = null;
    notifyListeners();
    try {
      final res = await _api.get('/dashboard');
      final data = res['data'] as Map<String, dynamic>?;
      if (data != null) {
        if (data['user'] is Map<String, dynamic>) {
          _user = _parseUser(data['user'] as Map<String, dynamic>);
        }
        _profileCreditScore = (data['creditScore'] as num?)?.toInt();
        if (data['latestPrediction'] is Map<String, dynamic>) {
          _latestPrediction = _parsePrediction(
            data['latestPrediction'] as Map<String, dynamic>,
          );
        } else {
          _latestPrediction = null;
        }
      }
      await syncAllFromBackend();
    } catch (e) {
      _lastError = _errorMessage(e);
    } finally {
      _isTabLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchEmiHistory() async {
    if (_api.authToken == null) return;
    _isTabLoading = true;
    _lastError = null;
    notifyListeners();
    try {
      final res = await _api.get('/emi/history');
      final list = res['data'] as List<dynamic>? ?? const [];
      _emiHistory = list
          .map((e) => _parseEmiSummary(e as Map<String, dynamic>))
          .toList();
      if (_emiHistory.isNotEmpty) {
        _latestEmi = _emiHistory.first;
      }
    } catch (e) {
      _lastError = _errorMessage(e);
    } finally {
      _isTabLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchPredictionHistory() async {
    if (_api.authToken == null) return;
    _isTabLoading = true;
    _lastError = null;
    notifyListeners();
    try {
      final res = await _api.get('/history');
      final list = res['data'] as List<dynamic>? ?? const [];
      _history = list
          .map((e) => _parsePrediction(e as Map<String, dynamic>))
          .toList();
      _latestPrediction = _history.isNotEmpty ? _history.first : null;
    } catch (e) {
      _lastError = _errorMessage(e);
    } finally {
      _isTabLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProfile() async {
    if (_api.authToken == null) return;
    _isTabLoading = true;
    _lastError = null;
    notifyListeners();
    try {
      final res = await _api.get('/dashboard/profile');
      final data = res['data'] as Map<String, dynamic>?;
      if (data != null) {
        if (data['user'] is Map<String, dynamic>) {
          _user = _parseUser(data['user'] as Map<String, dynamic>);
        }
        _profileCreditScore = (data['creditScore'] as num?)?.toInt();
      }
    } catch (e) {
      _lastError = _errorMessage(e);
    } finally {
      _isTabLoading = false;
      notifyListeners();
    }
  }

  // -------------------- FULL BACKEND SYNC --------------------

  Future<void> syncAllFromBackend() async {
    if (_api.authToken == null) return;
    try {
      final results = await Future.wait([
        _api.get('/financial-info'),
        _api.get('/loan-requirement/summary'),
        _api.get('/history'),
        _api.get('/documents'),
        _api.get('/dashboard/notifications'),
        _api.get('/guidance/tips'),
        _api.get('/guidance/debt-management'),
        _api.get('/settings'),
        _api.get('/settings/privacy-policy'),
        _api.get('/settings/terms'),
      ]);

      final finData = results[0]['data'] as Map<String, dynamic>?;
      if (finData != null) _financialProfile = _parseFinancialProfile(finData);

      final loanSummaryData = results[1]['data'] as Map<String, dynamic>?;
      final reqData = loanSummaryData?['requirement'] as Map<String, dynamic>?;
      final emiData = loanSummaryData?['emiSummary'] as Map<String, dynamic>?;
      if (reqData != null) _loanRequirement = _parseLoanRequirement(reqData);
      if (emiData != null) _latestEmi = _parseEmiSummary(emiData);

      final historyList = results[2]['data'] as List<dynamic>?;
      if (historyList != null) {
        _history = historyList
            .map((e) => _parsePrediction(e as Map<String, dynamic>))
            .toList();
        _latestPrediction = _history.isNotEmpty ? _history.first : null;
      }

      final docList = results[3]['data'] as List<dynamic>?;
      if (docList != null) {
        _documents = docList
            .map((e) => _parseDocument(e as Map<String, dynamic>))
            .toList();
      }

      final notifData = results[4]['data'] as Map<String, dynamic>?;
      final notifList = notifData?['notifications'] as List<dynamic>?;
      if (notifList != null) {
        _notifications = notifList
            .map((e) => _parseNotification(e as Map<String, dynamic>))
            .toList();
      }

      final tipsList = results[5]['data'] as List<dynamic>?;
      if (tipsList != null) {
        _financialTips = tipsList
            .map((e) => _parseGuidance(e as Map<String, dynamic>))
            .toList();
      }

      final debtList = results[6]['data'] as List<dynamic>?;
      if (debtList != null) {
        _debtSuggestions = debtList
            .map((e) => _parseGuidance(e as Map<String, dynamic>))
            .toList();
      }

      final settingsData = results[7]['data'] as Map<String, dynamic>?;
      if (settingsData != null) {
        _settings = UserSettings(
          pushNotifications: settingsData['pushNotifications'] as bool? ?? true,
          emailAlerts: settingsData['emailAlerts'] as bool? ?? true,
          biometricLogin: settingsData['biometricLogin'] as bool? ?? false,
          aiInsightsSharing: settingsData['aiInsightsSharing'] as bool? ?? true,
        );
      }

      final privacyData = results[8]['data'] as Map<String, dynamic>?;
      final privacyList = privacyData?['sections'] as List<dynamic>?;
      if (privacyList != null) {
        _privacyPolicySections = privacyList.map((e) => e.toString()).toList();
      }

      final termsData = results[9]['data'] as Map<String, dynamic>?;
      final termsList = termsData?['sections'] as List<dynamic>?;
      if (termsList != null) {
        _termsSections = termsList.map((e) => e.toString()).toList();
      }

      notifyListeners();
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
    }
  }

  // -------------------- 2. PROFILE & NOTIFICATIONS --------------------

  Future<bool> updateUser(AuthUser updated) async {
    _lastError = null;
    try {
      final res = await _api.put(
        '/dashboard/profile',
        body: {
          'fullName': updated.fullName,
          'email': updated.email,
          'phone': updated.phone,
          'city': updated.city,
          'panNumber': updated.panNumber,
        },
      );
      final data = res['data'] as Map<String, dynamic>?;
      _user = data != null ? _parseUser(data) : updated;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<void> markNotificationRead(String id) async {
    try {
      await _api.patch('/dashboard/notifications/$id/read');
      _notifications = _notifications
          .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
          .toList();
      notifyListeners();
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
    }
  }

  Future<void> markAllNotificationsRead() async {
    try {
      await _api.patch('/dashboard/notifications/read-all');
      _notifications = _notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();
      notifyListeners();
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
    }
  }

  Future<void> deletePredictionRecord(String id) async {
    try {
      await _api.delete('/history/$id');
      _history.removeWhere((p) => p.id == id);
      _latestPrediction = _history.isNotEmpty ? _history.first : null;
      notifyListeners();
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
    }
  }

  // -------------------- 3. FINANCIAL INFORMATION --------------------

  Future<bool> updateFinancialProfile(FinancialProfile updated) async {
    _lastError = null;
    try {
      final res = await _api.put(
        '/financial-info',
        body: {
          'age': updated.age,
          'maritalStatus': updated.maritalStatus,
          'dependents': updated.dependents,
          'education': updated.education,
          'employmentType': updated.employmentType,
          'employerName': updated.employerName,
          'yearsOfExperience': updated.yearsOfExperience,
          'monthlySalary': updated.monthlySalary,
          'otherMonthlyIncome': updated.otherMonthlyIncome,
          'hasExistingLoans': updated.hasExistingLoans,
          'existingLoanCount': updated.existingLoanCount,
          'existingMonthlyEmi': updated.existingMonthlyEmi,
          'creditScore': updated.creditScore,
          'creditUtilizationPercent': updated.creditUtilizationPercent,
          'missedPaymentsLastYear': updated.missedPaymentsLastYear,
          'housingExpense': updated.housingExpense,
          'livingExpense': updated.livingExpense,
          'otherExpenses': updated.otherExpenses,
        },
      );
      final data = res['data'] as Map<String, dynamic>?;
      _financialProfile =
          data != null ? _parseFinancialProfile(data) : updated;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // -------------------- 4. LOAN REQUIREMENT --------------------

  Future<bool> updateLoanRequirement(LoanRequirement updated) async {
    _lastError = null;
    try {
      await _api.put(
        '/loan-requirement',
        body: {
          'loanAmount': updated.loanAmount,
          'tenureYears': updated.tenureYears,
          'annualInterestRate': updated.annualInterestRate,
          'purpose': updated.purpose,
        },
      );
      final summaryRes = await _api.get('/loan-requirement/summary');
      final data = summaryRes['data'] as Map<String, dynamic>?;
      if (data?['requirement'] is Map<String, dynamic>) {
        _loanRequirement = _parseLoanRequirement(
          data!['requirement'] as Map<String, dynamic>,
        );
      } else {
        _loanRequirement = updated;
      }
      if (data?['emiSummary'] is Map<String, dynamic>) {
        _latestEmi = _parseEmiSummary(
          data!['emiSummary'] as Map<String, dynamic>,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // -------------------- 5. AI ELIGIBILITY PREDICTION --------------------

  Future<PredictionResult?> runAiPrediction() async {
    _lastError = null;
    try {
      final res = await _api.post('/predictions/run');
      final parsed = _parsePrediction(res['data'] as Map<String, dynamic>);
      _latestPrediction = parsed;
      _history.insert(0, parsed);
      // Refresh notifications from backend
      final notifRes = await _api.get('/dashboard/notifications');
      final notifData = notifRes['data'] as Map<String, dynamic>?;
      final notifList = notifData?['notifications'] as List<dynamic>?;
      if (notifList != null) {
        _notifications = notifList
            .map((e) => _parseNotification(e as Map<String, dynamic>))
            .toList();
      }
      notifyListeners();
      return parsed;
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
      return null;
    }
  }

  // -------------------- 6. EMI CALCULATOR --------------------

  Future<EmiSummary?> calculateEmi({
    required double principal,
    required double annualInterestRate,
    required int tenureYears,
  }) async {
    _lastError = null;
    try {
      final res = await _api.post(
        '/emi/calculate',
        body: {
          'principal': principal,
          'annualInterestRate': annualInterestRate,
          'tenureYears': tenureYears,
        },
      );
      final calc =
          (res['data'] as Map<String, dynamic>)['calculation']
              as Map<String, dynamic>;
      _latestEmi = _parseEmiSummary(calc);
      _emiHistory.insert(0, _latestEmi!);
      notifyListeners();
      return _latestEmi;
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
      return null;
    }
  }

  // -------------------- 8. DOCUMENT MANAGEMENT --------------------

  Future<bool> addDocument(LoanDocument document) async {
    _lastError = null;
    try {
      final res = await _api.post(
        '/documents/upload',
        body: {
          'title': document.title,
          'category': document.category,
          'fileName': document.fileName,
          'fileSize': document.fileSize,
        },
      );
      final saved = _parseDocument(res['data'] as Map<String, dynamic>);
      _documents.insert(0, saved);
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeDocument(String id) async {
    _lastError = null;
    try {
      await _api.delete('/documents/$id');
      _documents.removeWhere((d) => d.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
      return false;
    }
  }

  // -------------------- 10. SETTINGS & SUPPORT --------------------

  Future<bool> updateSettings(UserSettings updated) async {
    _lastError = null;
    try {
      await _api.put(
        '/settings',
        body: {
          'pushNotifications': updated.pushNotifications,
          'emailAlerts': updated.emailAlerts,
          'biometricLogin': updated.biometricLogin,
          'aiInsightsSharing': updated.aiInsightsSharing,
        },
      );
      _settings = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _lastError = null;
    _setLoading(true);
    try {
      await _api.put(
        '/settings/change-password',
        body: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
      return true;
    } catch (e) {
      _lastError = _errorMessage(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> createSupportTicket({
    required String subject,
    required String message,
  }) async {
    _lastError = null;
    try {
      final res = await _api.post(
        '/settings/support',
        body: {'subject': subject, 'message': message},
      );
      final data = res['data'] as Map<String, dynamic>?;
      return data?['ticketNumber'] as String?;
    } catch (e) {
      _lastError = _errorMessage(e);
      notifyListeners();
      return null;
    }
  }

  // -------------------- JSON PARSERS --------------------

  AuthUser _parseUser(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      city: json['city'] as String? ?? '',
      panNumber: json['panNumber'] as String? ?? '',
      kycStatus: json['kycStatus'] as String? ?? '',
    );
  }

  FinancialProfile _parseFinancialProfile(Map<String, dynamic> json) {
    return FinancialProfile(
      age: (json['age'] as num?)?.toInt() ?? 0,
      maritalStatus: json['maritalStatus'] as String? ?? 'Single',
      dependents: (json['dependents'] as num?)?.toInt() ?? 0,
      education: json['education'] as String? ?? 'Graduate',
      employmentType: json['employmentType'] as String? ?? 'Salaried',
      employerName: json['employerName'] as String? ?? '',
      yearsOfExperience: (json['yearsOfExperience'] as num?)?.toDouble() ?? 0,
      monthlySalary: (json['monthlySalary'] as num?)?.toDouble() ?? 0,
      otherMonthlyIncome: (json['otherMonthlyIncome'] as num?)?.toDouble() ?? 0,
      hasExistingLoans: json['hasExistingLoans'] as bool? ?? false,
      existingLoanCount: (json['existingLoanCount'] as num?)?.toInt() ?? 0,
      existingMonthlyEmi: (json['existingMonthlyEmi'] as num?)?.toDouble() ?? 0,
      creditScore: (json['creditScore'] as num?)?.toInt() ?? 300,
      creditUtilizationPercent:
          (json['creditUtilizationPercent'] as num?)?.toDouble() ?? 0,
      missedPaymentsLastYear:
          (json['missedPaymentsLastYear'] as num?)?.toInt() ?? 0,
      housingExpense: (json['housingExpense'] as num?)?.toDouble() ?? 0,
      livingExpense: (json['livingExpense'] as num?)?.toDouble() ?? 0,
      otherExpenses: (json['otherExpenses'] as num?)?.toDouble() ?? 0,
    );
  }

  LoanRequirement _parseLoanRequirement(Map<String, dynamic> json) {
    return LoanRequirement(
      loanAmount: (json['loanAmount'] as num?)?.toDouble() ?? 50000,
      tenureYears: (json['tenureYears'] as num?)?.toInt() ?? 1,
      annualInterestRate:
          (json['annualInterestRate'] as num?)?.toDouble() ?? 8.0,
      purpose: json['purpose'] as String? ?? 'Debt Consolidation',
    );
  }

  EmiSummary _parseEmiSummary(Map<String, dynamic> json) {
    return EmiSummary(
      principal: (json['principal'] as num?)?.toDouble() ?? 0,
      annualInterestRate:
          (json['annualInterestRate'] as num?)?.toDouble() ?? 0,
      tenureYears: (json['tenureYears'] as num?)?.toInt() ?? 1,
      monthlyEmi: (json['monthlyEmi'] as num?)?.toDouble() ?? 0,
      totalInterest: (json['totalInterest'] as num?)?.toDouble() ?? 0,
      totalPayment: (json['totalPayment'] as num?)?.toDouble() ?? 0,
    );
  }

  PredictionResult _parsePrediction(Map<String, dynamic> json) {
    final rawFactors = json['factors'] as List<dynamic>? ?? const [];
    final rawSuggestions = json['suggestions'] as List<dynamic>? ?? const [];
    return PredictionResult(
      id: (json['assessmentCode'] ?? json['_id'] ?? '').toString(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      loanAmount: (json['loanAmount'] as num?)?.toDouble() ?? 0,
      tenureYears: (json['tenureYears'] as num?)?.toInt() ?? 1,
      interestRate: (json['interestRate'] as num?)?.toDouble() ?? 0,
      estimatedEmi: (json['estimatedEmi'] as num?)?.toDouble() ?? 0,
      approvalProbability:
          (json['approvalProbability'] as num?)?.toDouble() ?? 0,
      isEligible: json['isEligible'] as bool? ?? false,
      riskBand: json['riskBand'] as String? ?? 'Moderate Risk',
      dtiRatio: (json['dtiRatio'] as num?)?.toDouble() ?? 0,
      creditScore: (json['creditScore'] as num?)?.toInt() ?? 300,
      factors: rawFactors.map((f) {
        final map = f as Map<String, dynamic>;
        return PredictionFactor(
          title: map['title'] as String? ?? '',
          impact: map['impact'] as String? ?? '',
          description: map['description'] as String? ?? '',
          isPositive: map['isPositive'] as bool? ?? true,
        );
      }).toList(),
      suggestions: rawSuggestions.map((e) => e.toString()).toList(),
    );
  }

  LoanDocument _parseDocument(Map<String, dynamic> json) {
    return LoanDocument(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      fileName: json['fileName'] as String? ?? '',
      fileSize: json['fileSize'] as String? ?? '0 KB',
      uploadedAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      status: json['status'] as String? ?? 'Pending Review',
    );
  }

  AppNotification _parseNotification(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      isRead: json['isRead'] as bool? ?? false,
      timestamp:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  GuidanceArticle _parseGuidance(Map<String, dynamic> json) {
    return GuidanceArticle(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      actionPoint: json['actionPoint'] as String? ?? '',
    );
  }
}

/// Convenience accessor backed by `package:provider`.
class AppStateScope {
  AppStateScope._();

  static AppState of(BuildContext context, {bool listen = true}) {
    return Provider.of<AppState>(context, listen: listen);
  }
}
