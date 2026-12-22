import 'package:flutter/material.dart';
import 'package:gpt_markdown/gpt_markdown.dart';

/// Full markdown + LaTeX rendering for teacher messages, matching how the
/// DeepTutor web chat renders model output.
class TeacherMarkdown extends StatelessWidget {
  const TeacherMarkdown(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return GptMarkdown(
      text,
      style: style,
      useDollarSignsForLatex: true,
      codeBuilder: (context, name, code, closed) => AlignedCodeBlock(code: code),
    );
  }
}

/// Lays code out on a fixed character grid — CJK and full-width glyphs take
/// two cells, everything else one — so hand-drawn columns such as vertical
/// arithmetic stay aligned even when no monospace font covers Chinese.
class AlignedCodeBlock extends StatelessWidget {
  const AlignedCodeBlock({super.key, required this.code});

  final String code;

  static const _fontSize = 15.0;
  static const _cell = _fontSize * 0.62;
  static const _textColor = Color(0xFFE6E8EB);

  @override
  Widget build(BuildContext context) {
    final lines = code.replaceAll('\t', '    ').trimRight().split('\n');
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF282C34),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final line in lines) _line(line)],
        ),
      ),
    );
  }

  Widget _line(String line) {
    final cells = <Widget>[];
    for (final rune in line.runes) {
      final width = isWideCodePoint(rune) ? _cell * 2 : _cell;
      final char = String.fromCharCode(rune);
      cells.add(
        SizedBox(
          width: width,
          child: char == ' '
              ? null
              : Text(
                  char,
                  textAlign: TextAlign.center,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: const TextStyle(
                    fontSize: _fontSize,
                    height: 1.6,
                    color: _textColor,
                  ),
                ),
        ),
      );
    }
    return SizedBox(
      height: _fontSize * 1.6,
      child: Row(mainAxisSize: MainAxisSize.min, children: cells),
    );
  }
}

/// East Asian Wide / Fullwidth ranges, the glyphs terminals draw two cells wide.
bool isWideCodePoint(int rune) {
  return (rune >= 0x1100 && rune <= 0x115F) ||
      (rune >= 0x2E80 && rune <= 0x303E) ||
      (rune >= 0x3041 && rune <= 0x33FF) ||
      (rune >= 0x3400 && rune <= 0x4DBF) ||
      (rune >= 0x4E00 && rune <= 0x9FFF) ||
      (rune >= 0xA000 && rune <= 0xA4CF) ||
      (rune >= 0xAC00 && rune <= 0xD7A3) ||
      (rune >= 0xF900 && rune <= 0xFAFF) ||
      (rune >= 0xFE30 && rune <= 0xFE4F) ||
      (rune >= 0xFF00 && rune <= 0xFF60) ||
      (rune >= 0xFFE0 && rune <= 0xFFE6) ||
      (rune >= 0x1F300 && rune <= 0x1FAFF) ||
      (rune >= 0x20000 && rune <= 0x3FFFD);
}
