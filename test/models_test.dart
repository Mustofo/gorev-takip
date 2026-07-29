import 'package:flutter_test/flutter_test.dart';
import 'package:gorev_takip/data/initial_data.dart';
import 'package:gorev_takip/data/study_resources.dart';
import 'package:gorev_takip/models/task_item.dart';

void main() {
  test('görev modeli Hive haritasına dönüşüp geri yüklenir', () {
    final task = TaskItem(
      id: '1',
      title: 'Test görevi',
      description: 'Açıklama',
      categoryId: 'category-1',
      priority: TaskPriority.high,
      createdAt: DateTime(2026, 7, 16),
      dueDate: DateTime(2026, 7, 20),
      isCompleted: false,
      topicOrder: 2,
      planDay: 4,
      studyPhase: StudyPhase.foundation,
    );

    final restored = TaskItem.fromMap(task.toMap());

    expect(restored.id, task.id);
    expect(restored.title, task.title);
    expect(restored.topicOrder, 2);
    expect(restored.planDay, 4);
    expect(restored.studyPhase, StudyPhase.foundation);
  });

  test('80 günlük KPSS planı bugün başlar ve eksiksiz oluşturulur', () {
    final tasks = initialTasks();
    final days = tasks.map((task) => task.planDay).toSet();

    expect(tasks.length, greaterThan(80));
    expect(days, containsAll(List<int>.generate(80, (index) => index + 1)));
    expect(tasks.every((task) => task.isCompleted == false), isTrue);
    expect(tasks.every((task) => task.completedAt == null), isTrue);
    expect(tasks.first.dueDate, DateTime(2026, 7, 16, 18));
    expect(
      tasks.every(
        (task) =>
            task.description.contains('• Ne çalışılacak:') &&
            task.description.contains(
              '• Nereden çalışılacak: YouTube + ÖSYM eski sorular',
            ) &&
            task.description.contains('• Hedef:'),
      ),
      isTrue,
    );
  });

  test('KPSS ve DGS kategorileri akademik sırada oluşturulur', () {
    final categories = initialCategories(DateTime(2026, 7, 16));

    expect(categories.map((category) => category.name), [
      'KPSS Türkçe',
      'KPSS Matematik',
      'KPSS Tarih',
      'KPSS Coğrafya',
      'KPSS Vatandaşlık',
      'KPSS Güncel',
      'KPSS Deneme',
      'DGS Sayısal',
      'DGS Sözel',
    ]);
    expect(categories.map((category) => category.sortOrder), [
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      101,
      102,
    ]);
  });

  test('DGS yol haritası bütün konuları tamamlanmamış oluşturur', () {
    final tasks = initialDgsTasks();

    expect(tasks, hasLength(48));
    expect(tasks.every((task) => task.isCompleted == false), isTrue);
    expect(
      tasks.where((task) => task.categoryId == kDgsQuantitativeCategoryId),
      hasLength(32),
    );
    expect(
      tasks.where((task) => task.categoryId == kDgsVerbalCategoryId),
      hasLength(16),
    );
  });

  test('bütün KPSS görevlerinde video ve test kaynağı bulunur', () {
    for (final task in initialTasks()) {
      final resource = studyResourceFor(task);
      expect(Uri.parse(resource.videoUrl).isScheme('https'), isTrue);
      expect(Uri.parse(resource.testUrl).isScheme('https'), isTrue);
      expect(resource.videoTitle, isNotEmpty);
      expect(resource.testTitle, isNotEmpty);
    }
  });
}
