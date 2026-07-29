enum TaskPriority {
  low('Düşük', 1),
  medium('Orta', 2),
  high('Yüksek', 3);

  const TaskPriority(this.label, this.weight);
  final String label;
  final int weight;
}

enum StudyPhase {
  foundation('Temel'),
  intensive('Yoğun'),
  mockExam('Deneme'),
  finalReview('Final'),
  personal('Kişisel');

  const StudyPhase(this.label);
  final String label;
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.categoryId,
    required this.priority,
    required this.createdAt,
    required this.isCompleted,
    this.topicOrder = 999,
    this.planDay,
    this.studyPhase = StudyPhase.personal,
    this.completionGroup = '',
    this.dueDate,
    this.reminderDate,
    this.completedAt,
  });

  final String id;
  final String title;
  final String description;
  final String categoryId;
  final TaskPriority priority;
  final DateTime createdAt;
  final bool isCompleted;
  final int topicOrder;
  final int? planDay;
  final StudyPhase studyPhase;
  final String completionGroup;
  final DateTime? dueDate;
  final DateTime? reminderDate;
  final DateTime? completedAt;

  int get notificationId {
    var hash = 0x811c9dc5;
    for (final codeUnit in id.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  TaskItem copyWith({
    String? title,
    String? description,
    String? categoryId,
    TaskPriority? priority,
    DateTime? dueDate,
    DateTime? reminderDate,
    bool clearDueDate = false,
    bool clearReminderDate = false,
    bool? isCompleted,
    int? topicOrder,
    int? planDay,
    StudyPhase? studyPhase,
    String? completionGroup,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return TaskItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      priority: priority ?? this.priority,
      createdAt: createdAt,
      dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
      reminderDate: clearReminderDate
          ? null
          : reminderDate ?? this.reminderDate,
      isCompleted: isCompleted ?? this.isCompleted,
      topicOrder: topicOrder ?? this.topicOrder,
      planDay: planDay ?? this.planDay,
      studyPhase: studyPhase ?? this.studyPhase,
      completionGroup: completionGroup ?? this.completionGroup,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'categoryId': categoryId,
    'priority': priority.name,
    'createdAt': createdAt.toIso8601String(),
    'dueDate': dueDate?.toIso8601String(),
    'reminderDate': reminderDate?.toIso8601String(),
    'isCompleted': isCompleted,
    'topicOrder': topicOrder,
    'planDay': planDay,
    'studyPhase': studyPhase.name,
    'completionGroup': completionGroup,
    'completedAt': completedAt?.toIso8601String(),
  };

  factory TaskItem.fromMap(Map<dynamic, dynamic> map) {
    return TaskItem(
      id: map['id'] as String,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      categoryId: map['categoryId'] as String,
      priority: TaskPriority.values.byName(map['priority'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      dueDate: _date(map['dueDate']),
      reminderDate: _date(map['reminderDate']),
      isCompleted: (map['isCompleted'] as bool?) ?? false,
      topicOrder: (map['topicOrder'] as int?) ?? 999,
      planDay: map['planDay'] as int?,
      studyPhase: StudyPhase.values.byName(
        (map['studyPhase'] as String?) ?? StudyPhase.personal.name,
      ),
      completionGroup: (map['completionGroup'] as String?) ?? '',
      completedAt: _date(map['completedAt']),
    );
  }

  static DateTime? _date(dynamic value) {
    return value == null ? null : DateTime.parse(value as String);
  }
}
