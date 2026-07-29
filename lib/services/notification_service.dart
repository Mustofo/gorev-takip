import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/task_item.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final ValueNotifier<String?> selectedTaskId = ValueNotifier<String?>(null);
  bool _exactAlarmAllowed = false;
  bool _enabled = false;
  static const _studyReminderBaseId = 910000;
  static const _studyReminderDays = 7;
  static const _studyReminderHours = [9, 14, 20];

  Future<void> initialize() async {
    tz.initializeTimeZones();
    try {
      final timezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezone.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    }
    if (!kIsWeb && Platform.isWindows) return;

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationSelected,
    );
    _enabled = true;

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    final payload = launchDetails?.notificationResponse?.payload;
    if (launchDetails?.didNotificationLaunchApp == true && payload != null) {
      selectedTaskId.value = payload;
    }

    if (!kIsWeb && Platform.isAndroid) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.requestNotificationsPermission();
      _exactAlarmAllowed =
          await android?.requestExactAlarmsPermission() ?? false;
    } else if (!kIsWeb && Platform.isIOS) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  void _onNotificationSelected(NotificationResponse response) {
    if (response.payload case final String taskId when taskId.isNotEmpty) {
      selectedTaskId.value = taskId;
    }
  }

  Future<void> schedule(TaskItem task) async {
    if (!_enabled) return;
    final reminder = task.reminderDate;
    if (reminder == null || !reminder.isAfter(DateTime.now())) {
      await cancel(task);
      return;
    }

    await _plugin.zonedSchedule(
      id: task.notificationId,
      title: 'Görev hatırlatıcısı',
      body: task.title,
      scheduledDate: tz.TZDateTime.from(reminder, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_reminders',
          'Görev hatırlatıcıları',
          channelDescription: 'Görevler için zamanlanmış hatırlatmalar',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: _exactAlarmAllowed
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: task.id,
    );
  }

  Future<void> cancel(TaskItem task) async {
    if (!_enabled) return;
    await _plugin.cancel(id: task.notificationId);
  }

  Future<void> refreshStudyReminders(List<TaskItem> tasks) async {
    if (!_enabled) return;
    for (var day = 0; day < _studyReminderDays; day++) {
      for (var slot = 0; slot < _studyReminderHours.length; slot++) {
        await _plugin.cancel(id: _studyReminderBaseId + day * 10 + slot);
      }
    }

    final incomplete =
        tasks
            .where(
              (task) =>
                  !task.isCompleted &&
                  task.dueDate != null &&
                  !task.id.startsWith('seed-dgs-'),
            )
            .toList()
          ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    if (incomplete.isEmpty) return;

    final now = DateTime.now();
    var reminderIndex = 0;
    for (var day = 0; day < _studyReminderDays; day++) {
      final date = DateTime(
        now.year,
        now.month,
        now.day,
      ).add(Duration(days: day));
      for (var slot = 0; slot < _studyReminderHours.length; slot++) {
        final scheduled = DateTime(
          date.year,
          date.month,
          date.day,
          _studyReminderHours[slot],
        );
        if (!scheduled.isAfter(now)) continue;

        final dueByThen = incomplete.where((task) {
          final due = task.dueDate!;
          return !due.isAfter(
            DateTime(scheduled.year, scheduled.month, scheduled.day, 23, 59),
          );
        }).toList();
        final pool = dueByThen.isEmpty ? incomplete : dueByThen;
        final task = pool[reminderIndex % pool.length];
        reminderIndex++;
        final topic = task.title.split(' - ').last;

        await _plugin.zonedSchedule(
          id: _studyReminderBaseId + day * 10 + slot,
          title: 'Eksik çalışma var',
          body: '$topic konusu eksik. Bugün tamamla.',
          scheduledDate: tz.TZDateTime.from(scheduled, tz.local),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'study_focus_reminders',
              'Ders çalışma hatırlatmaları',
              channelDescription:
                  'Tamamlanmamış konular için düzenli odak hatırlatmaları',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: _exactAlarmAllowed
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          payload: task.id,
        );
      }
    }
  }
}
