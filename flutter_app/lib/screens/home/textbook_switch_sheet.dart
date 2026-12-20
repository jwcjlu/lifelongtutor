import 'package:flutter/material.dart';

import '../../models/student_profile.dart';
import '../../models/textbook.dart';

class TextbookSwitchSheet extends StatelessWidget {
  const TextbookSwitchSheet({
    super.key,
    required this.textbooks,
    required this.enrolled,
    this.activeTextbookId,
    this.onPicked,
    this.onAddTextbook,
  });

  final List<Textbook> textbooks;
  final List<StudentTextbook> enrolled;
  final String? activeTextbookId;
  final ValueChanged<Textbook>? onPicked;
  final VoidCallback? onAddTextbook;

  Color _coverColor(String subject) {
    switch (subject) {
      case 'chinese':
        return const Color(0xFFFF8A6B);
      case 'english':
        return const Color(0xFF8B6CF0);
      case 'science':
        return const Color(0xFF3CC08F);
      default:
        return const Color(0xFF4C8DF6);
    }
  }

  String _subjectName(String subject) {
    switch (subject) {
      case 'chinese':
        return '语文';
      case 'english':
        return '英语';
      case 'science':
        return '科学';
      default:
        return '数学';
    }
  }

  StudentTextbook? _progress(String textbookId) {
    for (final item in enrolled) {
      if (item.textbookId == textbookId) {
        return item;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFFF8F0),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD9CFC3),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    '切换当前教材',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2E2A26),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFF3ECE3),
                  ),
                  icon: const Icon(Icons.close, color: Color(0xFF7A726A)),
                ),
              ],
            ),
            const Text(
              '每本教材都有自己的学习进度',
              style: TextStyle(color: Color(0xFF7A726A), fontSize: 13),
            ),
            const SizedBox(height: 4),
            ...textbooks.map(_item),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: onAddTextbook,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF3F7DF6),
                  side: const BorderSide(color: Color(0xFF3F7DF6), width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: const Text(
                  '＋ 添加新教材',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE7F8F1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: Color(0xFF219A72), size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '切换教材不会丢失进度，随时可以回来',
                      style: TextStyle(color: Color(0xFF219A72), fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(Textbook book) {
    final selected = book.id == activeTextbookId;
    final progress = _progress(book.id);
    final completed = progress?.completedKps ?? 0;
    final total = progress?.totalKps ?? book.knowledgePoints;
    final percent = progress == null
        ? 0
        : (progress.overallMastery * 100).round();
    final color = _coverColor(book.subject);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onPicked == null ? null : () => onPicked!(book),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? const Color(0xFF3F7DF6) : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 64,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _subjectName(book.subject),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_subjectName(book.subject)} · 已掌握 $completed / $total 个知识点',
                        style: const TextStyle(
                          color: Color(0xFF7A726A),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: (percent / 100).clamp(0, 1),
                          minHeight: 6,
                          backgroundColor: const Color(0xFFF3ECE3),
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 36,
                  child: Column(
                    children: [
                      Text(
                        '$percent%',
                        style: const TextStyle(
                          color: Color(0xFF7A726A),
                          fontSize: 12,
                        ),
                      ),
                      if (selected) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
                            color: Color(0xFF3F7DF6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
