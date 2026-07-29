import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../data/initial_data.dart';
import '../models/task_item.dart';

class DgsRoadmapPage extends StatefulWidget {
  const DgsRoadmapPage({super.key, required this.controller});

  final TaskController controller;

  @override
  State<DgsRoadmapPage> createState() => _DgsRoadmapPageState();
}

class _DgsRoadmapPageState extends State<DgsRoadmapPage> {
  bool _showQuantitative = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 52,
        title: const Text(
          'DGS Yol Haritası',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, label: Text('Sayısal')),
                ButtonSegment(value: false, label: Text('Sözel')),
              ],
              selected: {_showQuantitative},
              onSelectionChanged: (selection) {
                setState(() => _showQuantitative = selection.first);
              },
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
            ),
          ),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final quantitative = _tasksFor(kDgsQuantitativeCategoryId);
          final verbal = _tasksFor(kDgsVerbalCategoryId);
          final all = [...quantitative, ...verbal];
          final completed = all
              .where(widget.controller.isRoadmapTopicCompleted)
              .length;
          final selectedTasks = _showQuantitative ? quantitative : verbal;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _RoadmapHeader(completed: completed, total: all.length),
              ),
              SliverToBoxAdapter(
                child: _RoadmapSection(
                  title: _showQuantitative ? 'Sayısal Yol' : 'Sözel Yol',
                  subtitle: '${selectedTasks.length} konu',
                  color: _showQuantitative
                      ? const Color(0xFF315B7D)
                      : const Color(0xFF4F7A68),
                  tasks: selectedTasks,
                  completionResolver: widget.controller.isRoadmapTopicCompleted,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          );
        },
      ),
    );
  }

  List<TaskItem> _tasksFor(String categoryId) {
    final tasks = widget.controller.tasks
        .where((task) => task.categoryId == categoryId)
        .toList();
    tasks.sort((a, b) => a.topicOrder.compareTo(b.topicOrder));
    return tasks;
  }
}

class _RoadmapHeader extends StatelessWidget {
  const _RoadmapHeader({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Konuları sırayla tamamla',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$completed / $total',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 8),
          Text(
            'Dersi izle, soruları çöz ve düğümü yeşile çevir.',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoadmapSection extends StatelessWidget {
  const _RoadmapSection({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.tasks,
    required this.completionResolver,
  });

  final String title;
  final String subtitle;
  final Color color;
  final List<TaskItem> tasks;
  final bool Function(TaskItem task) completionResolver;

  @override
  Widget build(BuildContext context) {
    const rowHeight = 112.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 34,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = tasks.length * rowHeight;
              return SizedBox(
                width: width,
                height: height,
                child: Stack(
                  children: [
                    CustomPaint(
                      size: Size(width, height),
                      painter: _RoadPainter(
                        count: tasks.length,
                        color: color,
                        completed: tasks.map(completionResolver).toList(),
                      ),
                    ),
                    for (var index = 0; index < tasks.length; index++)
                      _RoadNode(
                        task: tasks[index],
                        index: index,
                        width: width,
                        top: index * rowHeight + 20,
                        color: color,
                        completed: completionResolver(tasks[index]),
                        onTap: () => _showTopic(context, tasks[index]),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showTopic(BuildContext context, TaskItem task) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: Theme.of(
                  sheetContext,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              Text(task.description),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(
                    sheetContext,
                  ).colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Bu düğüm elle onaylanmaz. Aynı konu çalışma planında '
                  'tamamlandığında otomatik olarak yeşile döner.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoadNode extends StatelessWidget {
  const _RoadNode({
    required this.task,
    required this.index,
    required this.width,
    required this.top,
    required this.color,
    required this.completed,
    required this.onTap,
  });

  final TaskItem task;
  final int index;
  final double width;
  final double top;
  final Color color;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final leftSide = index.isEven;
    final nodeLeft = leftSide ? width * 0.20 - 32 : width * 0.80 - 32;
    final labelLeft = leftSide ? nodeLeft + 78 : 4.0;
    final labelWidth = leftSide ? width - labelLeft : nodeLeft - 16;
    final completedColor = const Color(0xFF3D9B69);
    final nodeColor = completed ? completedColor : color;
    final topic = task.title.split(' - ').last;

    return Positioned(
      top: top,
      left: 0,
      width: width,
      height: 72,
      child: Stack(
        children: [
          Positioned(
            left: nodeLeft,
            top: 0,
            child: Semantics(
              button: true,
              label: '$topic, ${completed ? 'tamamlandı' : 'bekliyor'}',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: completed
                        ? completedColor
                        : Theme.of(context).colorScheme.surfaceContainerHigh,
                    shape: BoxShape.circle,
                    border: Border.all(color: nodeColor, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: nodeColor.withValues(alpha: 0.18),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: completed
                        ? const Icon(Icons.check, color: Colors.white, size: 28)
                        : Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: nodeColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: labelLeft,
            top: 9,
            width: labelWidth,
            child: Text(
              topic,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: leftSide ? TextAlign.left : TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter({
    required this.count,
    required this.color,
    required this.completed,
  });

  final int count;
  final Color color;
  final List<bool> completed;

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2) return;
    const rowHeight = 112.0;
    final basePaint = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final completedPaint = Paint()
      ..color = const Color(0xFF3D9B69)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (var index = 0; index < count - 1; index++) {
      final start = Offset(
        index.isEven ? size.width * 0.20 : size.width * 0.80,
        index * rowHeight + 52,
      );
      final end = Offset(
        index.isEven ? size.width * 0.80 : size.width * 0.20,
        (index + 1) * rowHeight + 52,
      );
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          size.width / 2,
          start.dy + 24,
          size.width / 2,
          end.dy - 24,
          end.dx,
          end.dy,
        );
      canvas.drawPath(
        path,
        completed[index] && completed[index + 1] ? completedPaint : basePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) {
    return oldDelegate.completed != completed ||
        oldDelegate.count != count ||
        oldDelegate.color != color;
  }
}
