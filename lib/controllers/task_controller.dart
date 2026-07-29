import 'package:flutter/material.dart';

import '../data/local_database.dart';
import '../models/task_category.dart';
import '../models/task_item.dart';
import '../services/notification_service.dart';

enum TaskSort { academicPriority, dueDate, newest }

class TaskController extends ChangeNotifier {
  TaskController(this._database, this._notifications);

  final LocalDatabase _database;
  final NotificationService _notifications;
  List<TaskCategory> categories = [];
  List<TaskItem> tasks = [];
  bool isDarkMode = false;
  String? selectedCategoryId;
  String searchQuery = '';
  TaskSort sort = TaskSort.dueDate;

  void load() {
    categories = _database.readCategories();
    tasks = _database.readTasks();
    isDarkMode = _database.isDarkMode;
    selectedCategoryId = categories.isEmpty ? null : categories.first.id;
  }

  TaskCategory? categoryById(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  TaskItem? taskById(String id) {
    for (final task in tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  bool isRoadmapTopicCompleted(TaskItem roadmapTask) {
    if (roadmapTask.isCompleted) return true;
    final topic = _normalizeTopic(roadmapTask.title.split(' - ').last);
    return tasks.any((task) {
      if (!task.isCompleted || task.id == roadmapTask.id) return false;
      if (roadmapTask.completionGroup.isNotEmpty &&
          task.completionGroup == roadmapTask.completionGroup) {
        return true;
      }
      return _normalizeTopic(task.title).contains(topic);
    });
  }

  List<TaskItem> visibleTasks({required bool completed}) {
    final query = searchQuery.trim().toLowerCase();
    final result = tasks.where((task) {
      final matchesStatus = task.isCompleted == completed;
      final matchesCategory =
          selectedCategoryId == null || task.categoryId == selectedCategoryId;
      final matchesQuery =
          query.isEmpty ||
          task.title.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query);
      return matchesStatus && matchesCategory && matchesQuery;
    }).toList();

    result.sort((a, b) {
      return switch (sort) {
        TaskSort.academicPriority => _compareAcademicPriority(a, b),
        TaskSort.newest => b.createdAt.compareTo(a.createdAt),
        TaskSort.dueDate => _compareDueDates(a, b),
      };
    });
    return result;
  }

  int get completedToday {
    final now = DateTime.now();
    return tasks.where((task) {
      final date = task.completedAt;
      return date != null &&
          date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }).length;
  }

  int get completedThisWeek {
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    return tasks
        .where((task) => task.completedAt?.isAfter(start) ?? false)
        .length;
  }

  void setCategoryFilter(String? id) {
    selectedCategoryId = id;
    notifyListeners();
  }

  void setSearch(String value) {
    searchQuery = value;
    notifyListeners();
  }

  void setSort(TaskSort value) {
    sort = value;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    isDarkMode = !isDarkMode;
    await _database.setDarkMode(isDarkMode);
    notifyListeners();
  }

  Future<void> saveCategory(TaskCategory category) async {
    await _database.saveCategory(category);
    categories = _database.readCategories();
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    final affectedTasks = tasks.where((task) => task.categoryId == id).toList();
    for (final task in affectedTasks) {
      await _notifications.cancel(task);
      await _database.deleteTask(task.id);
    }
    await _database.deleteCategory(id);
    categories = _database.readCategories();
    if (selectedCategoryId == id) {
      selectedCategoryId = categories.isEmpty ? null : categories.first.id;
    }
    tasks = _database.readTasks();
    await _notifications.refreshStudyReminders(tasks);
    notifyListeners();
  }

  Future<void> saveTask(TaskItem task) async {
    await _database.saveTask(task);
    if (task.isCompleted) {
      await _notifications.cancel(task);
    } else {
      await _notifications.schedule(task);
    }
    tasks = _database.readTasks();
    await _notifications.refreshStudyReminders(tasks);
    notifyListeners();
  }

  Future<void> toggleTask(TaskItem task) async {
    final completed = !task.isCompleted;
    await saveTask(
      task.copyWith(
        isCompleted: completed,
        completedAt: completed ? DateTime.now() : null,
        clearCompletedAt: !completed,
      ),
    );
  }

  Future<void> deleteTask(TaskItem task) async {
    await _notifications.cancel(task);
    await _database.deleteTask(task.id);
    tasks = _database.readTasks();
    await _notifications.refreshStudyReminders(tasks);
    notifyListeners();
  }

  static int _compareDueDates(TaskItem a, TaskItem b) {
    if (a.dueDate == null && b.dueDate == null) {
      return b.createdAt.compareTo(a.createdAt);
    }
    if (a.dueDate == null) return 1;
    if (b.dueDate == null) return -1;
    return a.dueDate!.compareTo(b.dueDate!);
  }

  int _compareAcademicPriority(TaskItem a, TaskItem b) {
    final categoryA = categoryById(a.categoryId)?.sortOrder ?? 999;
    final categoryB = categoryById(b.categoryId)?.sortOrder ?? 999;
    final categoryOrder = categoryA.compareTo(categoryB);
    if (categoryOrder != 0) return categoryOrder;

    final topicOrder = a.topicOrder.compareTo(b.topicOrder);
    if (topicOrder != 0) return topicOrder;

    return _compareDueDates(a, b);
  }

  static String _normalizeTopic(String value) {
    return value
        .toLowerCase()
        .replaceAll('ı', 'i')
        .replaceAll('ş', 's')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
        .trim();
  }
}
