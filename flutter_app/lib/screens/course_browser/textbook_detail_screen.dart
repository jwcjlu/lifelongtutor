import 'package:flutter/material.dart';

import '../../models/textbook.dart';

typedef TextbookDetailLoader = Future<TextbookDetail> Function(String textbookId);
typedef TextbookEnroller = Future<EnrollResult> Function(String textbookId);

class TextbookDetailScreen extends StatefulWidget {
  const TextbookDetailScreen({
    super.key,
    required this.textbookId,
    required this.loadDetail,
    required this.enrollTextbook,
    this.onEnterLesson,
    this.onEnrolled,
  });

  final String textbookId;
  final TextbookDetailLoader loadDetail;
  final TextbookEnroller enrollTextbook;
  final VoidCallback? onEnterLesson;
  final VoidCallback? onEnrolled;

  @override
  State<TextbookDetailScreen> createState() => _TextbookDetailScreenState();
}

class _TextbookDetailScreenState extends State<TextbookDetailScreen> {
  late Future<TextbookDetail> _future;
  bool _enrolling = false;
  bool _enrolled = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _future = widget.loadDetail(widget.textbookId);
  }

  Future<void> _enroll() async {
    setState(() {
      _enrolling = true;
      _error = null;
    });
    try {
      await widget.enrollTextbook(widget.textbookId);
      if (!mounted) {
        return;
      }
      setState(() {
        _enrolled = true;
        _enrolling = false;
      });
      widget.onEnrolled?.call();
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _enrolling = false;
        _error = '报名失败，请稍后再试。';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: FutureBuilder<TextbookDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return const Center(child: Text('教材详情加载失败。'));
          }
          final detail = snapshot.data!;
          final book = detail.textbook;
          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF2F63D8), Color(0xFF3F7DF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                          ),
                          const Expanded(
                            child: Text(
                              '教材详情',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            width: 84,
                            height: 112,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2F63D8),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white24),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              '人教版\n义务教育教科书',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white, height: 1.4),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  book.publisher,
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    '推荐老师：李老师',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -18),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      _Stat(value: '${book.units}', label: '个单元'),
                      _Stat(value: '${book.knowledgePoints}', label: '个知识点'),
                      const _Stat(value: '约 15', label: '分钟 / 知识点'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            '教材目录',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '共 ${detail.modules.length} 个单元',
                          style: const TextStyle(
                            color: Color(0xFFA89F95),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...detail.modules.map(_ModuleSection.new),
                    if (_error != null)
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF3F7DF6),
                          ),
                          onPressed: _enrolling || _enrolled ? null : _enroll,
                          child: Text(_enrolled ? '已加入学习' : '开始学习这本教材'),
                        ),
                      ),
                      if (_enrolled && widget.onEnterLesson != null) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: widget.onEnterLesson,
                            child: const Text('进入课堂'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Color(0xFF7A726A), fontSize: 12)),
        ],
      ),
    );
  }
}

class _ModuleSection extends StatelessWidget {
  const _ModuleSection(this.module);

  final TextbookModule module;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE8DCC8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '第${module.order}单元 · ${module.name}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            if (module.sourcePages.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(module.sourcePages, style: const TextStyle(color: Color(0xFF5B6775))),
            ],
            const SizedBox(height: 8),
            ...module.knowledgePoints.map(
              (kp) => Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(kp.name),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
