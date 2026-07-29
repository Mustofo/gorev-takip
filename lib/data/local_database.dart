import 'package:hive_flutter/hive_flutter.dart';

import '../models/task_category.dart';
import '../models/task_item.dart';
import 'initial_data.dart';

class LocalDatabase {
  static const _categoriesBoxName = 'categories';
  static const _tasksBoxName = 'tasks';
  static const _settingsBoxName = 'settings';

  late final Box<dynamic> _categoriesBox;
  late final Box<dynamic> _tasksBox;
  late final Box<dynamic> _settingsBox;

  Future<void> initialize() async {
    await Hive.initFlutter();
    _categoriesBox = await Hive.openBox<dynamic>(_categoriesBoxName);
    _tasksBox = await Hive.openBox<dynamic>(_tasksBoxName);
    _settingsBox = await Hive.openBox<dynamic>(_settingsBoxName);
    await _seedInitialData();
  }

  List<TaskCategory> readCategories() {
    final items = _categoriesBox.values
        .map((value) => TaskCategory.fromMap(Map<dynamic, dynamic>.from(value)))
        .toList();
    items.sort((a, b) {
      final order = a.sortOrder.compareTo(b.sortOrder);
      return order != 0 ? order : a.createdAt.compareTo(b.createdAt);
    });
    return items;
  }

  List<TaskItem> readTasks() {
    return _tasksBox.values
        .map((value) => TaskItem.fromMap(Map<dynamic, dynamic>.from(value)))
        .toList();
  }

  Future<void> saveCategory(TaskCategory category) {
    return _categoriesBox.put(category.id, category.toMap());
  }

  Future<void> deleteCategory(String id) => _categoriesBox.delete(id);

  Future<void> saveTask(TaskItem task) {
    return _tasksBox.put(task.id, task.toMap());
  }

  Future<void> deleteTask(String id) => _tasksBox.delete(id);

  bool get isDarkMode => _settingsBox.get('darkMode', defaultValue: false);

  Future<void> setDarkMode(bool value) {
    return _settingsBox.put('darkMode', value);
  }

  Future<void> _seedInitialData() async {
    final seedVersion = _settingsBox.get('seedVersion', defaultValue: 0) as int;
    if (seedVersion >= kCurrentSeedVersion) return;

    // Yalnızca önceki seed görevlerini kaldır; kullanıcı görevlerini koru.
    for (final id in ['task-sample-1', 'task-sample-2', 'task-sample-3']) {
      await _tasksBox.delete(id);
    }
    final previousSeedTasks = <String, TaskItem>{};
    for (final value in _tasksBox.values) {
      final task = TaskItem.fromMap(Map<dynamic, dynamic>.from(value));
      if (task.id.startsWith('seed-study-') ||
          task.id.startsWith('seed-dgs-')) {
        previousSeedTasks[task.id] = task;
      }
    }
    final oldSeedKeys = _tasksBox.keys
        .where(
          (key) =>
              key is String &&
              (key.startsWith('seed-kpss-') || key.startsWith('seed-study-')),
        )
        .toList();
    await _tasksBox.deleteAll(oldSeedKeys);

    final now = DateTime.now();
    for (final category in initialCategories(now)) {
      await saveCategory(category);
    }
    for (final task in [...initialTasks(), ...initialDgsTasks()]) {
      final previous = previousSeedTasks[task.id];
      await saveTask(
        previous == null
            ? task
            : task.copyWith(
                isCompleted: previous.isCompleted,
                completedAt: previous.completedAt,
                reminderDate: previous.reminderDate,
              ),
      );
    }

    for (final legacyId in [
      'category-kpss',
      'category-personal',
      'category-shopping',
    ]) {
      if (!_hasTasksForCategory(legacyId)) {
        await _categoriesBox.delete(legacyId);
      }
    }
    await _settingsBox.put('seeded', true);
    await _settingsBox.put('seedVersion', kCurrentSeedVersion);
  }

  bool _hasTasksForCategory(String categoryId) {
    return _tasksBox.values.any((value) {
      final map = Map<dynamic, dynamic>.from(value);
      return map['categoryId'] == categoryId;
    });
  }
}
