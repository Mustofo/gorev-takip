import 'package:flutter/material.dart';

class TaskCategory {
  const TaskCategory({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
    this.sortOrder = 999,
    this.subtitle = '',
  });

  final String id;
  final String name;
  final int colorValue;
  final DateTime createdAt;
  final int sortOrder;
  final String subtitle;

  Color get color => Color(colorValue);

  TaskCategory copyWith({
    String? name,
    int? colorValue,
    int? sortOrder,
    String? subtitle,
  }) {
    return TaskCategory(
      id: id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt,
      sortOrder: sortOrder ?? this.sortOrder,
      subtitle: subtitle ?? this.subtitle,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'colorValue': colorValue,
    'createdAt': createdAt.toIso8601String(),
    'sortOrder': sortOrder,
    'subtitle': subtitle,
  };

  factory TaskCategory.fromMap(Map<dynamic, dynamic> map) {
    return TaskCategory(
      id: map['id'] as String,
      name: map['name'] as String,
      colorValue: map['colorValue'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
      sortOrder: (map['sortOrder'] as int?) ?? 999,
      subtitle: (map['subtitle'] as String?) ?? '',
    );
  }
}
