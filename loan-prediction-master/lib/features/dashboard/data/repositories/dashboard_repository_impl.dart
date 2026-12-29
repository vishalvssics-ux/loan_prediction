import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/dashboard_repository.dart';

class DashboardLocalDataSource {
  List<AppNotification> fetchNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'N-01',
        title: 'AI Eligibility Score Ready',
        message:
            'Your latest personal loan assessment achieved an 84% approval probability.',
        timestamp: now.subtract(const Duration(hours: 2)),
        category: 'Prediction',
      ),
      AppNotification(
        id: 'N-02',
        title: 'Credit Score Updated',
        message:
            'Your simulated CIBIL score improved to 765 (+12 pts this quarter).',
        timestamp: now.subtract(const Duration(days: 1)),
        category: 'Credit',
      ),
      AppNotification(
        id: 'N-03',
        title: 'KYC Document Verified',
        message: 'PAN Card and Salary Slip have passed automated verification.',
        timestamp: now.subtract(const Duration(days: 3)),
        isRead: true,
        category: 'Documents',
      ),
    ];
  }
}

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this.localDataSource);
  final DashboardLocalDataSource localDataSource;

  @override
  List<AppNotification> getNotifications() =>
      localDataSource.fetchNotifications();
}
