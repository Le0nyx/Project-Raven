import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'debug_service.dart';
import '../models/calendar_event.dart';

/// Service for managing local notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  final DebugService _debugService = DebugService();
  bool _initialized = false;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      _debugService.info('Initializing notification service...', source: 'NotificationService');
      
      // Initialize timezone database
      tz.initializeTimeZones();
      
      // Android initialization settings
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      
      // iOS initialization settings
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTap,
      );

      _initialized = true;
      _debugService.info('Notification service initialized', source: 'NotificationService');
    } catch (e) {
      _debugService.error('Failed to initialize notifications: $e', source: 'NotificationService');
    }
  }

  /// Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    _debugService.debug('Notification tapped: ${response.payload}', source: 'NotificationService');
  }

  /// Request notification permissions
  Future<bool> requestPermissions() async {
    try {
      _debugService.info('Requesting notification permissions...', source: 'NotificationService');
      
      if (_notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>() != null) {
        final granted = await _notifications
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()!
            .requestNotificationsPermission();
        _debugService.info(
          'Android notification permission: ${granted == true ? "✅ GRANTED" : "❌ DENIED"}',
          source: 'NotificationService'
        );
        return granted ?? false;
      }
      
      if (_notifications.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>() != null) {
        final granted = await _notifications
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()!
            .requestPermissions(alert: true, badge: true, sound: true);
        _debugService.info(
          'iOS notification permission: ${granted == true ? "✅ GRANTED" : "❌ DENIED"}',
          source: 'NotificationService'
        );
        return granted ?? false;
      }
      
      _debugService.debug('Platform does not require explicit permission request', source: 'NotificationService');
      return true;
    } catch (e) {
      _debugService.error('Failed to request notification permissions: $e', source: 'NotificationService');
      return false;
    }
  }

  /// Schedule notification for an event based on notification timing setting
  Future<void> scheduleEventNotification(CalendarEvent event) async {
    try {
      await initialize();
      
      // Don't schedule if notification timing is set to none
      if (event.notificationTiming == NotificationTiming.none) {
        _debugService.info(
          'Skipping notification (timing set to none) - Event: "${event.title}"',
          source: 'NotificationService'
        );
        return;
      }
      
      final eventDateTime = event.fullDateTime;
      final notificationDuration = event.notificationTiming.duration!;
      final notificationTime = eventDateTime.subtract(notificationDuration);
      final notificationId = event.id.hashCode;
      
      _debugService.debug(
        'Attempting to schedule notification - Event: "${event.title}", '
        'Event Time: $eventDateTime, Notification Time: $notificationTime (${event.notificationTiming.label}), '
        'Notification ID: $notificationId',
        source: 'NotificationService'
      );
      
      // Don't schedule if notification time is in the past
      if (notificationTime.isBefore(DateTime.now())) {
        _debugService.warning(
          '⏭️ Skipping notification (time in past) - Event: "${event.title}", '
          'Notification Time: $notificationTime',
          source: 'NotificationService'
        );
        return;
      }

      const androidDetails = AndroidNotificationDetails(
        'event_reminders',
        'Event Reminders',
        channelDescription: 'Notifications for upcoming events',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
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

      final scheduledDate = tz.TZDateTime.from(notificationTime, tz.local);
      
      // Determine notification title based on timing
      String notificationTitle;
      if (event.notificationTiming == NotificationTiming.atTime) {
        notificationTitle = 'Event Now: ${event.title}';
      } else if (event.notificationTiming == NotificationTiming.day1) {
        notificationTitle = 'Event Tomorrow: ${event.title}';
      } else {
        notificationTitle = 'Upcoming Event: ${event.title}';
      }
      
      await _notifications.zonedSchedule(
        notificationId,
        notificationTitle,
        'Your event "${event.title}" is at ${event.formatTime()}',
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: event.id,
      );

      _debugService.info(
        '✅ Notification scheduled successfully - Event: "${event.title}", '
        'ID: $notificationId, Scheduled for: $notificationTime (${event.notificationTiming.label})',
        source: 'NotificationService'
      );
    } catch (e) {
      _debugService.error(
        '❌ Failed to schedule notification - Event: "${event.title}", Error: $e',
        source: 'NotificationService'
      );
    }
  }

  /// Cancel notification for an event
  Future<void> cancelEventNotification(String eventId) async {
    try {
      final notificationId = eventId.hashCode;
      _debugService.debug(
        'Cancelling notification - Event ID: $eventId, Notification ID: $notificationId',
        source: 'NotificationService'
      );
      await _notifications.cancel(notificationId);
      _debugService.info(
        '✅ Notification cancelled - Event ID: $eventId',
        source: 'NotificationService'
      );
    } catch (e) {
      _debugService.error(
        '❌ Failed to cancel notification - Event ID: $eventId, Error: $e',
        source: 'NotificationService'
      );
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
      _debugService.info('Cancelled all notifications', source: 'NotificationService');
    } catch (e) {
      _debugService.error('Failed to cancel all notifications: $e', source: 'NotificationService');
    }
  }

  /// Show immediate notification (for testing)
  Future<void> showTestNotification() async {
    try {
      await initialize();
      
      const androidDetails = AndroidNotificationDetails(
        'test_channel',
        'Test Notifications',
        channelDescription: 'Test notification channel',
        importance: Importance.high,
        priority: Priority.high,
      );
      
      const iosDetails = DarwinNotificationDetails();
      
      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(
        999999,
        'Test Notification',
        'This is a test notification from Raven',
        notificationDetails,
      );

      _debugService.info('Sent test notification', source: 'NotificationService');
    } catch (e) {
      _debugService.error('Failed to send test notification: $e', source: 'NotificationService');
    }
  }
}
