import '../entities/app_notification.dart';

abstract class DashboardRepository {
  List<AppNotification> getNotifications();
}
