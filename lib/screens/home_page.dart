import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../models/task_category.dart';
import '../models/task_item.dart';
import '../widgets/task_card.dart';
import 'category_page.dart';
import 'dgs_roadmap_page.dart';
import 'task_detail_page.dart';
import 'task_form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.controller});

  final TaskController controller;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  bool _showCompleted = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 52,
        titleSpacing: 16,
        title: const Text(
          'KPSS 2026 Çalışma Planı',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'DGS yol haritası',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DgsRoadmapPage(controller: widget.controller),
              ),
            ),
            icon: const Icon(Icons.route_outlined, size: 21),
          ),
          IconButton(
            tooltip: widget.controller.isDarkMode
                ? 'Açık temaya geç'
                : 'Karanlık temaya geç',
            onPressed: widget.controller.toggleTheme,
            icon: Icon(
              widget.controller.isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 21,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Menü',
            icon: const Icon(Icons.more_vert, size: 21),
            onSelected: (value) {
              if (value == 'categories') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CategoryPage(controller: widget.controller),
                  ),
                );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'categories', child: Text('Dersleri yönet')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'Çalışma ekle',
        onPressed: () => _openForm(context),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final selected = _selectedCategory;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProgressSummary(controller: widget.controller),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: Text(
                    'Dersler',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
                _LessonRail(controller: widget.controller),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selected?.name ?? 'Çalışma planı',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (selected?.subtitle.isNotEmpty == true)
                              Text(
                                selected!.subtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      _SortButton(controller: widget.controller),
                    ],
                  ),
                ),
                _SearchField(
                  controller: widget.controller,
                  textController: _searchController,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: false, label: Text('Çalışılacak')),
                      ButtonSegment(value: true, label: Text('Tamamlandı')),
                    ],
                    selected: {_showCompleted},
                    onSelectionChanged: (selection) {
                      setState(() => _showCompleted = selection.first);
                    },
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
                Expanded(
                  child: _TaskList(
                    controller: widget.controller,
                    completed: _showCompleted,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  TaskCategory? get _selectedCategory {
    final id = widget.controller.selectedCategoryId;
    return id == null ? null : widget.controller.categoryById(id);
  }

  Future<void> _openForm(BuildContext context, [TaskItem? task]) async {
    if (widget.controller.categories.isEmpty) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CategoryPage(controller: widget.controller),
        ),
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormPage(controller: widget.controller, task: task),
      ),
    );
  }
}

class _ProgressSummary extends StatelessWidget {
  const _ProgressSummary({required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    final kpssCategoryIds = controller.categories
        .where((category) => category.name.startsWith('KPSS '))
        .map((category) => category.id)
        .toSet();
    final kpssTasks = controller.tasks
        .where((task) => kpssCategoryIds.contains(task.categoryId))
        .toList();
    final total = kpssTasks.length;
    final completed = kpssTasks.where((task) => task.isCompleted).length;
    final progress = total == 0 ? 0.0 : completed / total;
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  '80 günlük akademik program',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$completed / $total oturum',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    );
  }
}

class _LessonRail extends StatelessWidget {
  const _LessonRail({required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    final categories = controller.categories
        .where((category) => category.name.startsWith('KPSS '))
        .toList();
    return SizedBox(
      height: 84,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = controller.selectedCategoryId == category.id;
          final hasStudyToday = controller.tasks.any(
            (task) =>
                task.categoryId == category.id &&
                !task.isCompleted &&
                task.dueDate != null &&
                DateUtils.isSameDay(task.dueDate, DateTime.now()),
          );
          return SizedBox(
            width: 152,
            child: Material(
              color: selected
                  ? category.color.withValues(alpha: 0.18)
                  : Theme.of(context).colorScheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: selected
                      ? category.color
                      : Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => controller.setCategoryFilter(category.id),
                child: Padding(
                  padding: const EdgeInsets.all(11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 28,
                            decoration: BoxDecoration(
                              color: category.color,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              category.name.replaceFirst('KPSS ', ''),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (hasStudyToday) ...[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFFD64545),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                          ],
                          Text(
                            '${category.sortOrder}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        category.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.textController});

  final TaskController controller;
  final TextEditingController textController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: textController,
        onChanged: controller.setSearch,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          isDense: true,
          hintText: 'Bu derste konu ara',
          prefixIcon: const Icon(Icons.search, size: 19),
          suffixIcon: controller.searchQuery.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    textController.clear();
                    controller.setSearch('');
                  },
                  icon: const Icon(Icons.close, size: 18),
                ),
        ),
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<TaskSort>(
      tooltip: 'Sıralama',
      initialValue: controller.sort,
      onSelected: controller.setSort,
      icon: const Icon(Icons.swap_vert, size: 21),
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: TaskSort.academicPriority,
          child: Text('Akademik öncelik'),
        ),
        PopupMenuItem(value: TaskSort.dueDate, child: Text('Çalışma tarihi')),
        PopupMenuItem(value: TaskSort.newest, child: Text('En yeni eklenen')),
      ],
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({required this.controller, required this.completed});

  final TaskController controller;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final tasks = controller.visibleTasks(completed: completed);
    if (tasks.isEmpty) {
      return Center(
        child: Text(
          completed
              ? 'Bu derste tamamlanan çalışma yok.'
              : 'Bu derste bekleyen çalışma yok.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 72),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskCard(
          task: task,
          category: controller.categoryById(task.categoryId),
          onToggle: () => controller.toggleTask(task),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  TaskDetailPage(controller: controller, taskId: task.id),
            ),
          ),
          onEdit: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TaskFormPage(controller: controller, task: task),
            ),
          ),
          onDelete: () => _confirmDelete(context, task),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, TaskItem task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çalışma silinsin mi?'),
        content: Text('"${task.title}" kalıcı olarak silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.deleteTask(task);
  }
}
