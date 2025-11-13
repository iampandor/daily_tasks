// TEMPORARILY DISABLED - Workmanager is incompatible with Flutter 3.27
// This file will be re-enabled when upgrading to Flutter 3.32+ or using an alternative
/*
import 'package:workmanager/workmanager.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';

// This callback is executed in a separate isolate by the Workmanager plugin
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // Initialize Hive in the background isolate
    await Hive.initFlutter();
    
    // Open boxes
    final tasksBox = await Hive.openBox<Map>('tasks');
    final itemsBox = await Hive.openBox<Map>('task_items');
    
    // Perform your midnight task here
    // For example: reset daily tasks, send notifications, etc.
    print('Background task executed at midnight: $task');
    
    // Example: Count incomplete tasks
    int incompleteCount = 0;
    for (var itemKey in itemsBox.keys) {
      final itemData = itemsBox.get(itemKey) as Map;
      if (!(itemData['is_completed'] as bool)) {
        incompleteCount++;
      }
    }
    
    // Show notification
    if (incompleteCount > 0) {
      await _showNotification(
        'Daily Tasks Reminder',
        'You have $incompleteCount incomplete tasks!',
      );
    }
    
    // Close boxes
    await tasksBox.close();
    await itemsBox.close();
    
    return Future.value(true);
  });
}

// Helper function to show notifications
Future<void> _showNotification(String title, String body) async {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'daily_tasks_channel',
    'Daily Tasks',
    channelDescription: 'Notifications for daily task reminders',
    importance: Importance.high,
    priority: Priority.high,
  );

  const NotificationDetails notificationDetails = NotificationDetails(
    android: androidDetails,
  );

  await flutterLocalNotificationsPlugin.show(
    0,
    title,
    body,
    notificationDetails,
  );
}

class BackgroundService {
  static final BackgroundService _instance = BackgroundService._internal();
  factory BackgroundService() => _instance;
  BackgroundService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Initialize the background service
  Future<void> initialize() async {
    // Initialize notifications
    await _initializeNotifications();

    // Initialize Workmanager
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: true, // Set to false in production
    );

    // Schedule the midnight task
    await scheduleMidnightTask();
  }

  // Initialize local notifications
  Future<void> _initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(initializationSettings);

    // Request permission for Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Schedule a task to run every day at midnight
  Future<void> scheduleMidnightTask() async {
    // Calculate time until next midnight
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 0);
    final timeUntilMidnight = midnight.difference(now);

    // Register a periodic task that runs daily
    await Workmanager().registerPeriodicTask(
      'midnight_task',
      'midnightTask',
      frequency: const Duration(days: 1),
      initialDelay: timeUntilMidnight,
      constraints: Constraints(
        networkType: NetworkType.not_required,
      ),
    );

    print('Midnight task scheduled. Next run at: $midnight');
  }

  // Cancel all background tasks
  Future<void> cancelAll() async {
    await Workmanager().cancelAll();
  }

  // Show a test notification (for debugging)
  Future<void> showTestNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'daily_tasks_channel',
      'Daily Tasks',
      channelDescription: 'Notifications for daily task reminders',
      importance: Importance.high,
      priority: Priority.high,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _notificationsPlugin.show(
      0,
      'Test Notification',
      'Background service is working!',
      notificationDetails,
    );
  }
}
*/
