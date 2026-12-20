import 'package:material_ui/material_ui.dart';

import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import 'common.dart';

class TestTile extends StatelessWidget {
  const TestTile({
    super.key,
    required this.test,
    this.onTap,
    this.onDelete,
    this.onExport,
  });

  final TestItem test;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final ValueChanged<String>? onExport;

  @override
  Widget build(BuildContext context) {
    final done = test.isDone;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AtgColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              done ? Icons.assignment_turned_in_outlined : Icons.assignment_outlined,
              color: AtgColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  test.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                const SizedBox(height: 3),
                Text(
                  '${test.subject} • ${test.questionCount} ${tr('savol')}'
                  '${done ? ' • ${test.correctAnswers}/${test.answeredQuestions} ${tr('to\'g\'ri')}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AtgColors.sub),
                ),
                const SizedBox(height: 2),
                Text(
                  formatDate(test.createdAt),
                  style: const TextStyle(fontSize: 11, color: AtgColors.sub),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (done)
            ScorePill(score: test.score)
          else
            const Icon(Icons.play_circle_outline, color: AtgColors.primary, size: 26),
          if (onExport != null)
            PopupMenuButton<String>(
              tooltip: tr('Yuklab olish'),
              icon: const Icon(Icons.download_outlined,
                  size: 20, color: AtgColors.sub),
              onSelected: onExport,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'pdf', child: Text('PDF')),
                PopupMenuItem(value: 'docx', child: Text('DOCX')),
                PopupMenuItem(value: 'txt', child: Text('TXT')),
              ],
            ),
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              tooltip: tr('O\'chirish'),
              icon: const Icon(Icons.delete_outline, size: 20, color: AtgColors.sub),
            ),
        ],
      ),
    );
  }
}
