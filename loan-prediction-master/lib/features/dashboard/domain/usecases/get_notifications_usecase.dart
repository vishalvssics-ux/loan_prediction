import '../entities/app_notification.dart';
import '../repositories/dashboard_repository.dart';

class GetNotificationsUseCase {
  const GetNotificationsUseCase(this.repository);
  final DashboardRepository repository;

  List<AppNotification> call() => repository.getNotifications();
}
