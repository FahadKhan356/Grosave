import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/pantry_item.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidInitSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosInitSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iosInitSettings,
    );

    await _plugin.initialize(settings: initSettings);
    _initialized = true;
  }

  Future<void> scheduleExpirationNotifications(PantryItem item) async {
    // Only schedule if we have an expiry date that is in the future
    if (item.expiryDate == null) return;

    // We want to trigger alarms at certain hours before expiry.
    // Let's assume the expiry date means 23:59:59 of that day.
    final expiryTime = DateTime(
      item.expiryDate!.year,
      item.expiryDate!.month,
      item.expiryDate!.day,
      23,
      59,
      59,
    );

    final now = DateTime.now();
    if (expiryTime.isBefore(now)) return;

    // We will use the item's hashCode combined with some integers as stable request IDs
    // so we can cancel/override them if the item is updated
    final baseId = item.id.hashCode.abs();

    await _scheduleIfFuture(
      id: baseId + 1,
      title: 'Item Expiring Soon!',
      body: '${item.name} expires in 24 hours.',
      scheduledTime: expiryTime.subtract(const Duration(hours: 24)),
    );

    await _scheduleIfFuture(
      id: baseId + 2,
      title: 'Expiring Today!',
      body: '${item.name} expires in 12 hours. Don\'t forget to use it!',
      scheduledTime: expiryTime.subtract(const Duration(hours: 12)),
    );

    await _scheduleIfFuture(
      id: baseId + 3,
      title: 'Last Chance',
      body: '${item.name} expires in 1 hour!',
      scheduledTime: expiryTime.subtract(const Duration(hours: 1)),
    );
  }

  Future<void> cancelNotifications(String itemId) async {
    final baseId = itemId.hashCode.abs();
    await _plugin.cancel(id: baseId + 1);
    await _plugin.cancel(id: baseId + 2);
    await _plugin.cancel(id: baseId + 3);
  }

  Future<void> _scheduleIfFuture({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    if (scheduledTime.isBefore(DateTime.now())) return;

    final tzDateTime = tz.TZDateTime.from(scheduledTime, tz.local);

    const androidDetails = AndroidNotificationDetails(
      'grosave_expiry_channel',
      'Expiration Alerts',
      channelDescription:
          'Notifications for items expiring soon in your pantry',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tzDateTime,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}
