import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuliahku/core/notifications/notification_service.dart';

/// Provider terpusat untuk [NotificationService] agar mudah di-override pada test.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return LocalNotificationService();
});
