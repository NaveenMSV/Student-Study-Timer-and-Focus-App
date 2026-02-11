import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  // 🔔 FIXED ID for focus timer (important for update / cancel)
  static const int _focusNotificationId = 999;

  // =============================
  // INIT (UNCHANGED + SAFE)
  // =============================
  static Future<void> init() async {
    const AndroidInitializationSettings androidInit =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(android: androidInit);

    await _notifications.initialize(settings);
  }

  // =============================
  // EXISTING SIMPLE NOTIFICATION (UNCHANGED)
  // =============================
  static Future<void> show({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'study_focus_channel',
      'Study Focus',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails details =
    NotificationDetails(android: androidDetails);

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  // =====================================================
  // 🔥 LIVE FOCUS TIMER NOTIFICATION (BACKGROUND)
  // =====================================================
  static Future<void> showFocusTimer({
    required String remainingTime,
    required bool isBreak,
  }) async {
    final AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'focus_timer_channel',
      'Focus Timer',
      channelDescription: 'Study focus timer running',
      importance: Importance.max,
      priority: Priority.high,
      ongoing: true, // ❗ cannot swipe away
      showWhen: false,
      onlyAlertOnce: true,
    );

    final NotificationDetails details =
    NotificationDetails(android: androidDetails);

    await _notifications.show(
      _focusNotificationId,
      'Study Focus',
      isBreak
          ? 'Break time • $remainingTime'
          : 'Focus time • $remainingTime',
      details,
    );
  }

  // =============================
  // ❌ CANCEL FOCUS NOTIFICATION
  // =============================
  static Future<void> cancelFocusTimer() async {
    await _notifications.cancel(_focusNotificationId);
  }
}
