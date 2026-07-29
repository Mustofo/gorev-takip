import 'package:flutter/material.dart';

import 'app.dart';
import 'controllers/task_controller.dart';
import 'data/local_database.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = LocalDatabase();
  await database.initialize();

  final notifications = NotificationService.instance;
  await notifications.initialize();

  final controller = TaskController(database, notifications)..load();
  await notifications.refreshStudyReminders(controller.tasks);
  runApp(GorevTakipApp(controller: controller, notifications: notifications));
}
