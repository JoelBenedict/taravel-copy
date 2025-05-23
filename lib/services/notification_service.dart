import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:travel_planning_app/models/travel_plan_model.dart';
import 'package:permission_handler/permission_handler.dart';

// https://pub.dev/packages/flutter_local_notifications
class NotificationService {
  static FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  // Initializing yung notification service
  static Future<void> initialize() async {
    if (_initialized) return;

    await Future(() => tz.initializeTimeZones());

    try {
      // Initializing the timezone data
      tz.setLocalLocation(tz.getLocation('Asia/Manila'));

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
      );

      final initialized = await plugin.initialize(
        settings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      if (initialized == true) {
        _initialized = true;
        print('✅ NotificationService initialized successfully');
        
        // Asking for permission moments
        await requestPermissions();
      } else {
        print('Failed to initialize NotificationService');
      }
    } catch (e) {
      print('Error initializing NotificationService: $e');
    }
  }

  // Handling when the notif is tapped. Just print huehue
  static void _onNotificationTapped(NotificationResponse response) {
    print('Notification tapped: ${response.payload}');
  }

  // Requesting for permission UwU
  static Future<bool> requestPermissions() async {
    try {

      // Checking and requesting for proper permission as you should
      if (await Permission.notification.isDenied) {
        final status = await Permission.notification.request();
        if (!status.isGranted) {
          print('Notification permission denied');
          return false;
        }
      }

      bool granted = true;
      
      try {
        final androidPlugin = plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        
        if (androidPlugin != null) {
          granted = await androidPlugin.requestNotificationsPermission() ?? false;
          
          // Requesting exact alarm permission para precise ang pag sched
          if (granted) {
            final exactAlarmPermission = await androidPlugin.requestExactAlarmsPermission();
            print('Exact alarm permission: $exactAlarmPermission');
          }
        }
      } catch (e) {
        print('Android plugin error: $e');
      }

      print('Notification permissions granted: $granted');
      return granted;
    } catch (e) {
      print('Error requesting notification permissions: $e');
      return false;
    }
  }

  // Scheduling a notification for a specific travel plan
  static Future<void> scheduleTravelPlanNotification({
    required TravelPlan travelPlan,
    required int notificationGapDays,
  }) async {
    try {
      if (!_initialized) {
        await initialize();
      }
      final timezone = tz.getLocation('Asia/Manila');

      // Ilang araw na lang before yung travelplan
      final notificationDateTime = travelPlan.startDate.subtract(
        Duration(days: notificationGapDays),
      );

      // Setting notif time
      final scheduledDate = tz.TZDateTime(
        timezone,
        notificationDateTime.year,
        notificationDateTime.month,
        notificationDateTime.day,
        23,
        19, 
        0, 
      );
    
      // Walang notif kung past na shea malamang
      // https://pub.dev/documentation/timezone/latest/timezone.standalone/TZDateTime-class.html
      final now = tz.TZDateTime.now(timezone);
      // https://api.flutter.dev/flutter/dart-core/DateTime/isBefore.html
      if (scheduledDate.isBefore(now)) {
        print('Notification date is in the past for plan: ${travelPlan.name}');
        print('Scheduled date: $scheduledDate, Current time: $now');
        print('\n');
        return;
      }

      // Unique ID for the notif
      final notificationId = travelPlan.id.hashCode.abs();

      final isInForeground = WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

      // CONTENT NG NOTIFICATION!
      final title = '🧳 Travel Reminder';
      final body = notificationGapDays == 1 
          ? 'Your trip "${travelPlan.name}" to ${travelPlan.location} starts tomorrow!'
          : 'Your trip "${travelPlan.name}" to ${travelPlan.location} starts in $notificationGapDays days!';

      if (scheduledDate.isBefore(now) && isInForeground) {
        print('🚨 Scheduled time has passed or is now. App is open. Showing now...');
        await plugin.show(
          notificationId,
          title,
          body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'travel_reminders',
              'Travel Reminders',
              channelDescription: 'Notifications for upcoming travel plans',
              importance: Importance.high,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
              enableVibration: true,
              playSound: true,
              autoCancel: true,
              category: AndroidNotificationCategory.reminder,
              showWhen: true,
            ),
          ),
          payload: travelPlan.id,
        );
        return;
      }

      if (scheduledDate.isBefore(now)) {
        print('Notification date is in the past for plan: ${travelPlan.name}');
        return;
      }

      await plugin.zonedSchedule(
        notificationId,
        title,
        body,
        scheduledDate,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'travel_reminders',
            'Travel Reminders',
            channelDescription: 'Notifications for upcoming travel plans',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            enableVibration: true,
            playSound: true,
            autoCancel: true,
            category: AndroidNotificationCategory.reminder,
            showWhen: true,
            when: scheduledDate.millisecondsSinceEpoch,
          ),
        ),
        payload: travelPlan.id,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      print('!! NOTIF FOR "${travelPlan.name}"');
      print('   Notification Date: $scheduledDate');
      print('   Days before travel: $notificationGapDays');
      print('   Notification ID: $notificationId');
      print('\n');

    } catch (e) {
      print('Error scheduling notification for ${travelPlan.name}: $e');
    }
  }

  // Cancelling yung notif for a specific travel plan
  static Future<void> cancelTravelPlanNotification(String travelPlanId) async {
    try {
      final notificationId = travelPlanId.hashCode.abs();
      await plugin.cancel(notificationId);
      print('Cancelled for travel plan: $travelPlanId (ID: $notificationId)');
    } catch (e) {
      print('Error cancelling notification for $travelPlanId: $e');
    }
  }

  // Cancelling all notifications
  static Future<void> cancelAllNotifications() async {
    try {
      await plugin.cancelAll();
      print('Cancelled all notifications');
    } catch (e) {
      print('Error cancelling all notifications: $e');
    }
  }

  // Schedule notifications for multiple travel plans
  static Future<void> scheduleAllTravelPlanNotifications({
    required List<TravelPlan> travelPlans,
    required int notificationGapDays,
  }) async {
    print('Scheduling notifications for ${travelPlans.length} travel plans...');
    
    for (final plan in travelPlans) {
      await scheduleTravelPlanNotification(
        travelPlan: plan,
        notificationGapDays: notificationGapDays,
      );
      
      // https://api.flutter.dev/flutter/dart-async/Future/Future.delayed.html
      // Small delay to avoid overwhelming the system
      await Future.delayed(const Duration(milliseconds: 100));
    }
    
    print('/ Finished scheduling notifications');
  }

  // Reschedule notifs kapag inedit yung notifGap
  static Future<void> rescheduleAllNotifications({
    required List<TravelPlan> travelPlans,
    required int notificationGapDays,
  }) async {
    print(' Rescheduling all notifications...');
    
    // Cancel all existing notifications first
    await cancelAllNotifications();
    
    // Wait a moment for cancellation to complete
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Schedule new notifications
    await scheduleAllTravelPlanNotifications(
      travelPlans: travelPlans,
      notificationGapDays: notificationGapDays,
    );
    
    print('/ Finished rescheduling notifications');
  }

  // Get all pending notification requests
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      return await plugin.pendingNotificationRequests();
    } catch (e) {
      print('Error getting pending notifications: $e');
      return [];
    }
  }


  // Test notification lang for proof na may nangyayari HAHHA
  static Future<void> showTestNotification() async {
    try {
      if (!_initialized) {
        await initialize();
      }

      await plugin.show(
        999999, // Test notification ID
        '🧪 Test Notification',
        'This is a test notification from TARAvel!',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'test_channel',
            'Test Notifications',
            channelDescription: 'Test notifications for debugging',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            enableVibration: true,
            playSound: true,
            autoCancel: true,
          ),
        ),
        payload: 'test_notification',
      );
      
      print('Test notification sent');
    } catch (e) {
      print('Error sending test notification: $e');
    }
  }

  // Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    try {

      final status = await Permission.notification.status;
      if (status.isGranted) {
        return true;
      }

      // Try Android plugin as fallback
      try {
        final androidPlugin = plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        
        if (androidPlugin != null) {
          final enabled = await androidPlugin.areNotificationsEnabled();
          return enabled ?? false;
        }
      } catch (e) {
        print('Android plugin check error: $e');
      }
      
      return false;
    } catch (e) {
      print('Error checking notification status: $e');
      return false;
    }
  }
}