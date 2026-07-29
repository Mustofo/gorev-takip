import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../models/task_item.dart';
import '../utils/date_formatters.dart';

class TaskFormPage extends StatefulWidget {
  const TaskFormPage({super.key, required this.controller, this.task});

  final TaskController controller;
  final TaskItem? task;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late String? _categoryId;
  late TaskPriority _priority;
  DateTime? _dueDate;
  DateTime? _reminderDate;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title);
    _descriptionController = TextEditingController(text: task?.description);
    _categoryId =
        task?.categoryId ??
        (widget.controller.categories.isEmpty
            ? null
            : widget.controller.categories.first.id);
    _priority = task?.priority ?? TaskPriority.medium;
    _dueDate = task?.dueDate;
    _reminderDate = task?.reminderDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Yeni görev' : 'Görevi düzenle'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: widget.task == null,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Çalışma başlığı',
                  hintText: 'KPSS Türkçe - Paragrafta Anlam',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Başlık gerekli'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Açıklama',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(Icons.folder_outlined),
                ),
                items: widget.controller.categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _categoryId = value),
                validator: (value) =>
                    value == null ? 'Bir kategori seçin' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TaskPriority>(
                initialValue: _priority,
                decoration: const InputDecoration(
                  labelText: 'Öncelik',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                items: TaskPriority.values
                    .map(
                      (priority) => DropdownMenuItem(
                        value: priority,
                        child: Text(priority.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _priority = value ?? _priority),
              ),
              const SizedBox(height: 24),
              _DateTile(
                icon: Icons.event_outlined,
                title: 'Bitiş tarihi',
                value: _dueDate == null ? 'Tarih ekle' : formatDate(_dueDate!),
                onTap: _pickDueDate,
                onClear: _dueDate == null
                    ? null
                    : () => setState(() => _dueDate = null),
              ),
              const SizedBox(height: 12),
              _DateTile(
                icon: Icons.notifications_outlined,
                title: 'Hatırlatma',
                value: _reminderDate == null
                    ? 'Tarih ve saat ekle'
                    : formatDateTime(_reminderDate!),
                onTap: _pickReminder,
                onClear: _reminderDate == null
                    ? null
                    : () => setState(() => _reminderDate = null),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(_saving ? 'Kaydediliyor...' : 'Görevi kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _pickReminder() async {
    final now = DateTime.now();
    final initial = _reminderDate ?? now.add(const Duration(hours: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    final result = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (!result.isAfter(DateTime.now())) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hatırlatma gelecekte olmalı.')),
        );
      }
      return;
    }
    setState(() => _reminderDate = result);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final old = widget.task;
    final task = TaskItem(
      id: old?.id ?? newId('task'),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      categoryId: _categoryId!,
      priority: _priority,
      createdAt: old?.createdAt ?? DateTime.now(),
      dueDate: _dueDate,
      reminderDate: _reminderDate,
      isCompleted: old?.isCompleted ?? false,
      completedAt: old?.completedAt,
      topicOrder: old?.topicOrder ?? 999,
      planDay: old?.planDay,
      studyPhase: old?.studyPhase ?? StudyPhase.personal,
      completionGroup: old?.completionGroup ?? '',
    );
    await widget.controller.saveTask(task);
    if (mounted) Navigator.pop(context);
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(value),
      trailing: onClear == null
          ? const Icon(Icons.chevron_right)
          : IconButton(onPressed: onClear, icon: const Icon(Icons.close)),
      onTap: onTap,
    );
  }
}
