import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:travel_planning_app/models/travel_plan_model.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  // Initialize the notification service
  static Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone data
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  // Handling the notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    // Handle the notification tap sa prof page
    print('Notification tapped: ${response.payload}');
  }

  // Request notification permissions
  static Future<bool> requestPermissions() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    bool granted = true;

    if (androidPlugin != null) {
      granted = await androidPlugin.requestNotificationsPermission() ?? false;
    }

    if (iosPlugin != null) {
      granted = await iosPlugin.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    return granted;
  }

  // Scheduling yung notification for a travel plan
  static Future<void> scheduleTravelPlanNotification({
    required TravelPlan travelPlan,
    required int notificationGapDays,
  }) async {
    if (!_initialized) await initialize();

    // Calculate notification date
    final notificationDate = travelPlan.startDate.subtract(
      Duration(days: notificationGapDays),
    );

    // Notificatino time will be midnight nung notif date huehue
    final scheduledDate = tz.TZDateTime(
      tz.local,
      notificationDate.year,
      notificationDate.month,
      notificationDate.day,
      0, // 12:00 AM (midnight)
      0, // 0 minutes
      0, // 0 seconds
    );

    // Don't schedule if notification date is in the past
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
      print('Notification date is in the past for plan: ${travelPlan.name}');
      return;
    }

    // Create unique notification ID based on travel plan ID
    final notificationId = travelPlan.id.hashCode;

    await _notifications.zonedSchedule(
      notificationId,
      'Travel Reminder 🧳',
      'Your trip "${travelPlan.name}" to ${travelPlan.location} is starting in $notificationGapDays day${notificationGapDays == 1 ? '' : 's'}!',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'travel_reminders',
          'Travel Reminders',
          channelDescription: 'Notifications for upcoming travel plans',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: travelPlan.id,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    print('Scheduled notification for ${travelPlan.name} on $scheduledDate');
  }

  // Cancel notification for a travel plan
  static Future<void> cancelTravelPlanNotification(String travelPlanId) async {
    final notificationId = travelPlanId.hashCode;
    await _notifications.cancel(notificationId);
    print('Cancelled notification for travel plan: $travelPlanId');
  }

  // Cancel all notifications
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    print('Cancelled all notifications');
  }

  // Schedule notifications for multiple travel plans
  static Future<void> scheduleAllTravelPlanNotifications({
    required List<TravelPlan> travelPlans,
    required int notificationGapDays,
  }) async {
    for (final plan in travelPlans) {
      await scheduleTravelPlanNotification(
        travelPlan: plan,
        notificationGapDays: notificationGapDays,
      );
    }
  }

  // Reschedule all notifications (useful when notification gap changes)
  static Future<void> rescheduleAllNotifications({
    required List<TravelPlan> travelPlans,
    required int notificationGapDays,
  }) async {
    // Cancel all existing notifications
    await cancelAllNotifications();

    // Schedule new notifications
    await scheduleAllTravelPlanNotifications(
      travelPlans: travelPlans,
      notificationGapDays: notificationGapDays,
    );
  }

  // Get all pending notification requests
  static Future<List<PendingNotificationRequest>>
      getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  // Print all pending notifications to console
  static Future<void> printPendingNotifications() async {
    final pending = await getPendingNotifications();
    print('=== PENDING NOTIFICATIONS ===');
    if (pending.isEmpty) {
      print('No pending notifications');
    } else {
      for (var notification in pending) {
        print('ID: ${notification.id}');
        print('Title: ${notification.title}');
        print('Body: ${notification.body}');
        print('Payload: ${notification.payload}');
        print('---');
      }
    }
    print('Total pending: ${pending.length}');
  }
}
