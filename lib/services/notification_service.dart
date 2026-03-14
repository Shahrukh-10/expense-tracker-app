import 'package:flutter/material.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  
  static const String _notificationEnabledKey = 'notifications_enabled';
  static const String _notificationTimeKey = 'notification_time_hour';
  
  /// Initialize the notification service
  Future<void> initialize() async {
    // Initialize timezone data
    tz_data.initializeTimeZones();
    
    // Android initialization settings
    const androidInitSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // iOS initialization settings
    const iosInitSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: androidInitSettings,
      iOS: iosInitSettings,
    );
    
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
    
    // Request permissions for Android 13+
    await _requestPermissions();
  }
  
  Future<void> _requestPermissions() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }
  
  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - navigate to analytics or home
    print('Notification tapped: ${response.payload}');
  }
  
  /// Schedule daily reminder notification
  Future<void> scheduleDailyReminder({int hour = 20, int minute = 0}) async {
    final prefs = await SharedPreferences.getInstance();
    final isEnabled = prefs.getBool(_notificationEnabledKey) ?? true;
    
    if (!isEnabled) return;
    
    // Cancel existing notifications first
    await cancelAllNotifications();
    
    // Notification messages to rotate through
    final messages = [
      NotificationMessage(
        title: '💰 Check Your Expenses',
        body: 'Review today\'s spending and stay on budget!',
      ),
      NotificationMessage(
        title: '📊 Analytics Update',
        body: 'See your spending insights and patterns.',
      ),
      NotificationMessage(
        title: '🎯 Budget Reminder',
        body: 'Are you on track with your monthly budget?',
      ),
      NotificationMessage(
        title: '💡 Expense Tip',
        body: 'Regular tracking leads to better financial health!',
      ),
      NotificationMessage(
        title: '📝 Log Your Expenses',
        body: 'Don\'t forget to add today\'s transactions.',
      ),
    ];
    
    // Schedule notification for each day of the week with different messages
    for (int i = 0; i < 7; i++) {
      final message = messages[i % messages.length];
      await _scheduleWeeklyNotification(
        id: i,
        day: i + 1, // 1 = Monday, 7 = Sunday
        hour: hour,
        minute: minute,
        title: message.title,
        body: message.body,
      );
    }
    
    print('Daily notifications scheduled for $hour:${minute.toString().padLeft(2, '0')}');
  }
  
  Future<void> _scheduleWeeklyNotification({
    required int id,
    required int day,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    
    // Find the next occurrence of this day of the week
    while (scheduledDate.weekday != day || scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    const androidDetails = AndroidNotificationDetails(
      'expense_tracker_daily',
      'Daily Reminders',
      channelDescription: 'Daily expense tracking reminders',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF667EEA),
      enableLights: true,
      enableVibration: true,
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }
  
  /// Show an immediate notification
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'expense_tracker_instant',
      'Instant Notifications',
      channelDescription: 'Immediate notifications',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF667EEA),
    );
    
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }
  
  /// Cancel all scheduled notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
  
  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }
  
  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationEnabledKey) ?? true;
  }
  
  /// Enable/disable notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationEnabledKey, enabled);
    
    if (enabled) {
      final hour = await getNotificationHour();
      await scheduleDailyReminder(hour: hour);
    } else {
      await cancelAllNotifications();
    }
  }
  
  /// Get the current notification hour
  Future<int> getNotificationHour() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_notificationTimeKey) ?? 20; // Default 8 PM
  }
  
  /// Set notification time
  Future<void> setNotificationTime(int hour) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_notificationTimeKey, hour);
    
    // Reschedule with new time
    final isEnabled = await areNotificationsEnabled();
    if (isEnabled) {
      await scheduleDailyReminder(hour: hour);
    }
  }
}

class NotificationMessage {
  final String title;
  final String body;
  
  NotificationMessage({required this.title, required this.body});
}
