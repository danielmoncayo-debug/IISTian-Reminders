import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/task.dart';

class NotificationService {
  /// Initialize notifications (call once, e.g., in main.dart)
  static Future<void> initialize() async {
    await AwesomeNotifications().initialize(
      'resource://drawable/app_icon',
      [
        NotificationChannel(
          channelKey: 'task_reminders',
          channelName: 'Task Reminders',
          channelDescription: 'Reminder notifications for tasks',
          defaultColor: Colors.blue,
          importance: NotificationImportance.High,
          channelShowBadge: true,
        )
      ],
      debug: true,
    );

    // Request permission (important for iOS)
    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
  }

  /// Schedule a notification for a task
  static Future<void> scheduleTaskNotification(Task task) async {
    // Cancel existing notification (important for editing)
    await AwesomeNotifications().cancel(task.key.hashCode);

    // Get local timezone
    String localTimeZone =
        await AwesomeNotifications().getLocalTimeZoneIdentifier();

    NotificationSchedule? schedule;

    switch (task.recurrence) {
      case 'Hourly':
        schedule = NotificationInterval(
          interval: 3600, // every hour
          timeZone: localTimeZone,
          repeats: true,
        );
        break;

      case 'Daily':
        schedule = NotificationCalendar(
          hour: task.scheduledDate.hour,
          minute: task.scheduledDate.minute,
          second: 0,
          repeats: true,
        );
        break;

      case 'Weekly':
        schedule = NotificationCalendar(
          weekday: task.scheduledDate.weekday,
          hour: task.scheduledDate.hour,
          minute: task.scheduledDate.minute,
          second: 0,
          repeats: true,
        );
        break;

      case 'Monthly':
        schedule = NotificationCalendar(
          day: task.scheduledDate.day,
          hour: task.scheduledDate.hour,
          minute: task.scheduledDate.minute,
          second: 0,
          repeats: true,
        );
        break;

      default: // None
        schedule = NotificationCalendar(
          year: task.scheduledDate.year,
          month: task.scheduledDate.month,
          day: task.scheduledDate.day,
          hour: task.scheduledDate.hour,
          minute: task.scheduledDate.minute,
          second: 0,
          repeats: false,
        );
    }

    // Schedule the notification
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: task.key.hashCode,
        channelKey: 'task_reminders',
        title: task.title,
        body:
            'Category: ${task.category} • Urgency: ${AppTheme.urgencyLabels[task.urgency]}',
        notificationLayout: NotificationLayout.Default,
      ),
      schedule: schedule,
    );
  }
}