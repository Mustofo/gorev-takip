import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/study_resources.dart';
import '../models/task_item.dart';

class StudyResourceButtons extends StatelessWidget {
  const StudyResourceButtons({
    super.key,
    required this.task,
    this.compact = false,
  });

  final TaskItem task;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final resource = studyResourceFor(task);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _open(context, resource.videoUrl),
            icon: const Icon(Icons.play_circle_outline, size: 18),
            label: Text(compact ? 'Video' : 'Videoyu izle'),
            style: OutlinedButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: () => _open(context, resource.testUrl),
            icon: const Icon(Icons.quiz_outlined, size: 18),
            label: Text(compact ? 'Test' : 'Test çöz'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 40),
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _open(BuildContext context, String value) async {
    final opened = await launchUrl(
      Uri.parse(value),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kaynak bağlantısı açılamadı.')),
      );
    }
  }
}
