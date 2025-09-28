import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import '../models/todo.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<bool> initialize() async {
    if (_initialized) return true;

    try {
      // Request permissions for Android 13+
      if (Platform.isAndroid) {
        final granted = await _requestAndroidPermissions();
        if (!granted) {
          print('❌ Notification permissions not granted');
          return false;
        }
      }

      // Initialize plugin settings
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      final initialized = await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      _initialized = initialized ?? false;

      if (_initialized) {
        await _createNotificationChannels();
        print('✅ Notification service initialized successfully');
      }

      return _initialized;
    } catch (e) {
      print('❌ Error initializing notifications: $e');
      return false;
    }
  }

  Future<bool> _requestAndroidPermissions() async {
    if (!Platform.isAndroid) return true;

    // Request notification permission for Android 13+
    final notificationStatus = await Permission.notification.status;
    if (notificationStatus.isDenied) {
      final result = await Permission.notification.request();
      if (result.isDenied) return false;
    }

    // Request exact alarm permission
    try {
      final plugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      if (plugin != null) {
        await plugin.requestExactAlarmsPermission();
      }
    } catch (e) {
      print('⚠️  Could not request exact alarm permission: $e');
    }

    return true;
  }

  Future<void> _createNotificationChannels() async {
    if (!Platform.isAndroid) return;

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin == null) return;

    // Deadline notifications channel
    const deadlineChannel = AndroidNotificationChannel(
      'todo_deadlines',
      'Task Deadlines',
      description: 'Notifications for task deadlines and reminders',
      importance: Importance.high,
      enableVibration: true,
      playSound: true,
    );

    // Instant notifications channel
    const instantChannel = AndroidNotificationChannel(
      'todo_instant',
      'Task Updates',
      description: 'Instant notifications for task completions',
      importance: Importance.high,
      enableVibration: true,
      playSound: true,
    );

    await androidPlugin.createNotificationChannel(deadlineChannel);
    await androidPlugin.createNotificationChannel(instantChannel);
  }

  void _onNotificationTapped(NotificationResponse response) {
    print('🔔 Notification tapped: ${response.payload}');
    // You can add navigation logic here
  }

  Future<bool> scheduleDeadlineNotifications(Todo todo) async {
    if (!_initialized || todo.deadline == null || todo.isDone) {
      return false;
    }

    try {
      final now = tz.TZDateTime.now(tz.local);
      final deadline = tz.TZDateTime.from(todo.deadline!, tz.local);

      // Don't schedule if deadline is in the past
      if (deadline.isBefore(now)) return false;

      // Cancel any existing notifications for this todo
      await cancelNotificationsForTodo(todo.id);

      int scheduledCount = 0;

      // Schedule 1 day before notification
      final oneDayBefore = deadline.subtract(Duration(days: 1));
      if (oneDayBefore.isAfter(now) && deadline.difference(now).inDays >= 1) {
        await _scheduleNotification(
          id: _getNotificationId(todo.id, '1day'),
          title: 'Task Due Tomorrow',
          body: '📅 "${todo.title}" is due tomorrow',
          scheduledDate: oneDayBefore,
          payload: todo.id,
        );
        scheduledCount++;
      }

      // Schedule 1 hour before notification
      final oneHourBefore = deadline.subtract(Duration(hours: 1));
      if (oneHourBefore.isAfter(now)) {
        await _scheduleNotification(
          id: _getNotificationId(todo.id, '1hour'),
          title: 'Task Due Soon!',
          body: '⏰ "${todo.title}" is due in 1 hour',
          scheduledDate: oneHourBefore,
          payload: todo.id,
        );
        scheduledCount++;
      }

      // Schedule at deadline
      if (deadline.isAfter(now)) {
        await _scheduleNotification(
          id: _getNotificationId(todo.id, 'deadline'),
          title: 'Task Deadline!',
          body: '🚨 "${todo.title}" is now due',
          scheduledDate: deadline,
          payload: todo.id,
        );
        scheduledCount++;
      }

      print('✅ Scheduled $scheduledCount notifications for: ${todo.title}');
      return scheduledCount > 0;
    } catch (e) {
      print('❌ Error scheduling notifications for ${todo.title}: $e');
      return false;
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    String? payload,
  }) async {
    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'todo_deadlines',
        'Task Deadlines',
        channelDescription: 'Notifications for task deadlines and reminders',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        enableVibration: true,
        playSound: true,
        ticker: 'Task Reminder',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        badgeNumber: 1,
      ),
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      // uiLocalNotificationDateInterpretation:
      //     UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_initialized) return;

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'todo_instant',
        'Task Updates',
        channelDescription: 'Instant notifications for task updates',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        enableVibration: true,
        playSound: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  Future<void> cancelNotificationsForTodo(String todoId) async {
    if (!_initialized) return;

    final ids = [
      _getNotificationId(todoId, '1day'),
      _getNotificationId(todoId, '1hour'),
      _getNotificationId(todoId, 'deadline'),
    ];

    for (final id in ids) {
      await _notifications.cancel(id);
    }
  }

  Future<void> cancelAllNotifications() async {
    if (!_initialized) return;
    await _notifications.cancelAll();
  }

  // Generate unique notification IDs
  int _getNotificationId(String todoId, String type) {
    return '${todoId}_$type'.hashCode.abs() % 2147483647;
  }

  // Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    if (!_initialized) return false;

    if (Platform.isAndroid) {
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await androidPlugin?.areNotificationsEnabled() ?? false;
    }

    return true; // iOS permissions are requested during initialization
  }

  // Get pending notifications (for debugging)
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_initialized) return [];
    return await _notifications.pendingNotificationRequests();
  }
}
