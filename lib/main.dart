import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'screens/calendar_screen.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize timezone
    tz.initializeTimeZones();
    print('Timezone initialized');

    // Initialize database
    await DatabaseService.instance.database;
    print('Database initialized');

    // Initialize notifications
    await NotificationService.initialize();
    print('Notifications initialized');

    // Request notification permissions
    await _requestPermissions();
  } catch (e) {
    print('Initialization error: $e');
  }

  runApp(const MyApp());
}

Future<void> _requestPermissions() async {
  // Request notification permission
  final notificationStatus = await Permission.notification.request();
  print('Notification permission: $notificationStatus');

  // For Android 13+ (API level 33+), request POST_NOTIFICATIONS permission
  if (await Permission.notification.isDenied) {
    await Permission.notification.request();
  }

  // Request exact alarm permission for Android 12+
  if (await Permission.scheduleExactAlarm.isDenied) {
    await Permission.scheduleExactAlarm.request();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calendar Task Manager',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const CalendarScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
