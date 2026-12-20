import 'package:flutter/material.dart';

import '../../models/exam_report.dart';
import 'exam_analyzing_screen.dart';
import 'exam_report_screen.dart';

typedef ExamDiagnoser = Future<ExamDiagnosisResult> Function();

class ExamDiagnoseScreen extends StatefulWidget {
  const ExamDiagnoseScreen({
    super.key,
    required this.diagnose,
    this.textbookName = '人教版数学三年级上册',
  });

  final ExamDiagnoser diagnose;
  final String textbookName;

  @override
  State<ExamDiagnoseScreen> createState() => _ExamDiagnoseScreenState();
}

class _ExamDiagnoseScreenState extends State<ExamDiagnoseScreen> {
  static const _bg = Color(0xFFFFF8F0);
  static const _ink = Color(0xFF2E2A26);
  static const _sub = Color(0xFF7A726A);
  static const _faint = Color(0xFFA89F95);
  static const _coral = Color(0xFFFF7A66);
  static const _blue = Color(0xFF3F7DF6);

  final _titleController = TextEditingController(text: '三年级数学期中考试');
  bool _loading = false;
  String? _error;
  String? _sourceHint;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final analyzing = Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ExamAnalyzingScreen(
            examTitle: _titleController.text.trim().isEmpty
                ? '三年级数学期中考试'
                : _titleController.text.trim(),
            textbookLabel: widget.textbookName,
          ),
        ),
      );
      final result = await widget.diagnose();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
      await analyzing;
      if (!mounted) {
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ExamReportScreen(result: result),
        ),
      );
    } catch (_) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      setState(() => _error = '试卷分析失败，请稍后再试。');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
                    icon: const Icon(Icons.arrow_back, color: _ink),
                  ),
                  const Expanded(
                    child: Text(
                      '上传试卷',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      '诊断记录',
                      style: TextStyle(color: _blue, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  const Text(
                    '拍下试卷，看看哪里还要加油',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '我会帮你找出薄弱的知识点，并安排巩固练习。',
                    style: TextStyle(fontSize: 13, color: _sub),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => setState(() => _sourceHint = '已选择试卷，开始分析时会识别题目'),
                    child: Container(
                      height: 236,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFFFF9A8A),
                          width: 2.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 110,
                            height: 96,
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3EE),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.description_outlined,
                              color: _coral,
                              size: 40,
                            ),
                          ),
                          const Text(
                            '把试卷放进框里，拍清楚一点',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '支持拍照、相册图片和 PDF 文件',
                            style: TextStyle(fontSize: 12, color: _faint),
                          ),
                          if (_sourceHint != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _sourceHint!,
                              style: const TextStyle(color: _coral, fontSize: 12),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _SourceButton(
                        icon: Icons.photo_camera,
                        label: '拍照',
                        color: _coral,
                        onTap: () => setState(() => _sourceHint = '已选择拍照试卷'),
                      ),
                      const SizedBox(width: 12),
                      _SourceButton(
                        icon: Icons.image_outlined,
                        label: '相册',
                        color: _blue,
                        onTap: () => setState(() => _sourceHint = '已选择相册图片'),
                      ),
                      const SizedBox(width: 12),
                      _SourceButton(
                        icon: Icons.picture_as_pdf_outlined,
                        label: 'PDF',
                        color: const Color(0xFF8B6CF0),
                        onTap: () => setState(() => _sourceHint = '已选择 PDF 文件'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '这份试卷属于哪本教材？',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _blue, width: 2),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4C8DF6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            '数学',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.textbookName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                '当前正在学习的教材',
                                style: TextStyle(color: _sub, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down, color: _sub),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '试卷名称（可以不填）',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: _sub,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFFF0E6DA)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _loading ? null : _run,
                      style: FilledButton.styleFrom(
                        backgroundColor: _coral,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: Text(_loading ? '正在分析…' : '开始分析'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '大约 30 秒完成，照片只用于分析试卷',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _faint, fontSize: 12),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 76,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 26),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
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
