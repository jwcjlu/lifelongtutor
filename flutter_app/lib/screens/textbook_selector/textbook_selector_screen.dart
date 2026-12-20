import 'package:flutter/material.dart';

import '../../models/textbook.dart';

typedef TextbookCatalogLoader = Future<List<Textbook>> Function();
typedef OpenTextbook = void Function(Textbook textbook);

class TextbookSelectorScreen extends StatefulWidget {
  const TextbookSelectorScreen({
    super.key,
    required this.loadTextbooks,
    this.onOpenTextbook,
  });

  final TextbookCatalogLoader loadTextbooks;
  final OpenTextbook? onOpenTextbook;

  @override
  State<TextbookSelectorScreen> createState() => _TextbookSelectorScreenState();
}

class _TextbookSelectorScreenState extends State<TextbookSelectorScreen> {
  static const _grades = ['一年级', '二年级', '三年级', '四年级', '五年级', '六年级'];
  static const _subjects = {
    '数学': 'math',
    '语文': 'chinese',
    '英语': 'english',
    '科学': 'science',
  };

  late Future<List<Textbook>> _future;
  final _searchController = TextEditingController();
  int _grade = 3;
  String _subjectLabel = '数学';

  @override
  void initState() {
    super.initState();
    _future = widget.loadTextbooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Textbook> _filtered(List<Textbook> books) {
    final query = _searchController.text.trim();
    final subject = _subjects[_subjectLabel];
    return books.where((book) {
      if (book.grade != _grade) {
        return false;
      }
      if (subject != null && book.subject != subject) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return book.name.contains(query) || book.publisher.contains(query);
    }).toList();
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text('选择教材'),
        backgroundColor: const Color(0xFFFFF8F0),
        foregroundColor: const Color(0xFF2E2A26),
        elevation: 0,
      ),
      body: FutureBuilder<List<Textbook>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('教材加载失败，请稍后再试。'));
          }
          final books = _filtered(snapshot.data ?? const []);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              TextField(
                key: const Key('book-search'),
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: '搜索教材名称、版本（如人教版、北师大版）…',
                  prefixIcon: const Icon(Icons.search, color: Color(0xFFA89F95)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFF0E6DA)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('年级', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _grades.length; i++)
                    ChoiceChip(
                      label: Text(_grades[i]),
                      selected: _grade == i + 1,
                      onSelected: (_) => setState(() => _grade = i + 1),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final label in _subjects.keys)
                    ChoiceChip(
                      label: Text(label),
                      selected: _subjectLabel == label,
                      onSelected: (_) => setState(() => _subjectLabel = label),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$_grade 年级 · $_subjectLabel · 上册',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '共 ${books.length} 个版本',
                    style: const TextStyle(color: Color(0xFFA89F95), fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (books.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: Text(
                    '没有找到匹配的教材，换个关键词试试吧',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...books.map(_bookCard),
            ],
          );
        },
      ),
    );
  }

  Widget _bookCard(Textbook book) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFF0E6DA)),
      ),
      child: InkWell(
        onTap: widget.onOpenTextbook == null
            ? null
            : () => widget.onOpenTextbook!(book),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 84,
                decoration: BoxDecoration(
                  color: _coverColor(book.subject),
                  borderRadius: BorderRadius.circular(10),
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.publisher,
                      style: const TextStyle(color: Color(0xFF7A726A)),
                    ),
                    const SizedBox(height: 4),
                    Text('${book.units} 个单元 · ${book.knowledgePoints} 个知识点'),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3ECE3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        '查看详情',
                        style: TextStyle(fontSize: 12, color: Color(0xFF7A726A)),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFFA89F95)),
            ],
          ),
        ),
      ),
    );
  }
}
