import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../models/task_item.dart';
import '../utils/date_formatters.dart';
import '../widgets/study_resource_buttons.dart';
import 'task_form_page.dart';

class TaskDetailPage extends StatelessWidget {
  const TaskDetailPage({
    super.key,
    required this.controller,
    required this.taskId,
  });

  final TaskController controller;
  final String taskId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final task = controller.taskById(taskId);
        if (task == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Görev bulunamadı.')),
          );
        }
        final category = controller.categoryById(task.categoryId);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Görev ayrıntısı'),
            actions: [
              IconButton(
                tooltip: 'Düzenle',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TaskFormPage(controller: controller, task: task),
                  ),
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Sil',
                onPressed: () => _delete(context, task),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: task.isCompleted,
                    onChanged: (_) => controller.toggleTask(task),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      task.title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                    ),
                  ),
                ],
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  task.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
              const SizedBox(height: 28),
              _InfoRow(
                icon: Icons.folder_outlined,
                label: 'Kategori',
                value: category?.name ?? 'Silinmiş kategori',
              ),
              _InfoRow(
                icon: Icons.flag_outlined,
                label: 'Öncelik',
                value: task.priority.label,
              ),
              if (task.planDay != null)
                _InfoRow(
                  icon: Icons.menu_book_outlined,
                  label: 'Program',
                  value: 'Gün ${task.planDay} • ${task.studyPhase.label}',
                ),
              if (task.dueDate != null)
                _InfoRow(
                  icon: Icons.event_outlined,
                  label: 'Bitiş tarihi',
                  value: formatDate(task.dueDate!),
                ),
              if (task.reminderDate != null)
                _InfoRow(
                  icon: Icons.notifications_outlined,
                  label: 'Hatırlatma',
                  value: formatDateTime(task.reminderDate!),
                ),
              if (task.completedAt != null)
                _InfoRow(
                  icon: Icons.task_alt,
                  label: 'Tamamlandı',
                  value: formatDateTime(task.completedAt!),
                ),
              const SizedBox(height: 20),
              Text(
                'Çalışma kaynakları',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              StudyResourceButtons(task: task),
            ],
          ),
        );
      },
    );
  }

  Future<void> _delete(BuildContext context, TaskItem task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Görev silinsin mi?'),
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
    if (confirmed == true) {
      await controller.deleteTask(task);
      if (context.mounted) Navigator.pop(context);
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      trailing: Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
