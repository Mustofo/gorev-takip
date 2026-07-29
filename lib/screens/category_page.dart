import 'package:flutter/material.dart';

import '../controllers/task_controller.dart';
import '../models/task_category.dart';
import '../utils/date_formatters.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.controller});

  final TaskController controller;

  static const colors = [
    Color(0xFF5B67F1),
    Color(0xFF00A896),
    Color(0xFFFF8A4C),
    Color(0xFFEF476F),
    Color(0xFF8E5ADB),
    Color(0xFF168AAD),
    Color(0xFF6A994E),
    Color(0xFFB56576),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kategoriler')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('Kategori ekle'),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (controller.categories.isEmpty) {
            return const Center(child: Text('Henüz kategori yok.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: controller.categories.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final category = controller.categories[index];
              final count = controller.tasks
                  .where((task) => task.categoryId == category.id)
                  .length;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: category.color.withValues(alpha: 0.18),
                    child: Text(
                      '${category.sortOrder}',
                      style: TextStyle(
                        color: category.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  title: Text(category.name),
                  subtitle: Text(
                    category.subtitle.isEmpty
                        ? '$count çalışma'
                        : '${category.subtitle} • $count çalışma',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showEditor(context, category: category);
                      } else {
                        _confirmDelete(context, category, count);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Düzenle')),
                      PopupMenuItem(value: 'delete', child: Text('Sil')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showEditor(
    BuildContext context, {
    TaskCategory? category,
  }) async {
    final nameController = TextEditingController(text: category?.name);
    final subtitleController = TextEditingController(text: category?.subtitle);
    var selectedColor = category?.color ?? colors.first;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            category == null ? 'Kategori ekle' : 'Kategoriyi düzenle',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Kategori adı'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subtitleController,
                decoration: const InputDecoration(
                  labelText: 'Akademik ağırlık',
                  hintText: '≈30 soru • En kritik',
                ),
              ),
              const SizedBox(height: 20),
              const Text('Renk'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: colors.map((color) {
                  final selected = color == selectedColor;
                  return InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: () => setDialogState(() => selectedColor = color),
                    child: CircleAvatar(
                      backgroundColor: color,
                      child: selected
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                await controller.saveCategory(
                  category?.copyWith(
                        name: name,
                        colorValue: selectedColor.toARGB32(),
                        subtitle: subtitleController.text.trim(),
                      ) ??
                      TaskCategory(
                        id: newId('category'),
                        name: name,
                        colorValue: selectedColor.toARGB32(),
                        createdAt: DateTime.now(),
                        subtitle: subtitleController.text.trim(),
                        sortOrder: controller.categories.isEmpty
                            ? 1
                            : controller.categories
                                      .map((item) => item.sortOrder)
                                      .reduce((a, b) => a > b ? a : b) +
                                  1,
                      ),
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    subtitleController.dispose();
  }

  Future<void> _confirmDelete(
    BuildContext context,
    TaskCategory category,
    int count,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kategori silinsin mi?'),
        content: Text(
          count == 0
              ? '"${category.name}" kategorisi silinecek.'
              : '"${category.name}" ve bu kategorideki $count görev silinecek.',
        ),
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
    if (confirmed == true) await controller.deleteCategory(category.id);
  }
}
