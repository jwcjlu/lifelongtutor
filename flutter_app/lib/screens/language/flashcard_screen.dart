import 'package:flutter/material.dart';

import '../../models/word_entry.dart';

typedef WordPracticer = Future<WordEntry> Function(String wordId);

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({
    super.key,
    required this.word,
    this.practiceWord,
    this.onSpeak,
  });

  final WordEntry word;
  final WordPracticer? practiceWord;
  final Future<void> Function(String text)? onSpeak;

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  bool _flipped = false;
  String _voice = '英音';
  String _written = '认';

  static const _pinyin = {
    '认真': 'rèn zhēn',
    '勇敢': 'yǒng gǎn',
    '温暖': 'wēn nuǎn',
    '观察': 'guān chá',
    '快乐': 'kuài lè',
  };

  String get _py => _pinyin[widget.word.word] ?? '';

  String get _meaning {
    if (widget.word.word == '认真') {
      return 'conscientious · 做事专心，不马虎';
    }
    return widget.word.definition.isEmpty
        ? widget.word.word
        : widget.word.definition;
  }

  Future<void> _rate() async {
    final practice = widget.practiceWord;
    if (practice == null) {
      return;
    }
    await practice(widget.word.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 20, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                      ),
                      const Expanded(
                        child: Text(
                          '五维词汇练习 · 3/12',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: const LinearProgressIndicator(
                      value: 0.25,
                      minHeight: 6,
                      backgroundColor: Color(0xFFF3ECE3),
                      color: Color(0xFF3F7DF6),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Center(
                    child: Container(
                      width: 170,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3ECE3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          _Seg(label: '闪卡', active: true),
                          _Seg(label: '听写'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => setState(() => _flipped = !_flipped),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              _Pill(
                                label: _flipped ? '已翻面 · 点击可翻回' : '正面 · 点击翻面',
                                bg: const Color(0xFFE7F0FF),
                                fg: const Color(0xFF3F7DF6),
                              ),
                              const Spacer(),
                              const _Pill(
                                label: '背诵中',
                                bg: Color(0xFFFFF2D9),
                                fg: Color(0xFFE08E12),
                              ),
                            ],
                          ),
                          if (!_flipped) ...[
                            const SizedBox(height: 6),
                            Text(
                              widget.word.word,
                              style: const TextStyle(
                                fontSize: 52,
                                letterSpacing: 6,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (_py.isNotEmpty)
                              Text(
                                _py,
                                style: const TextStyle(
                                  color: Color(0xFF3F7DF6),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(
                              _meaning,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF5D5853),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8F0),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                widget.word.word == '认真'
                                    ? '例句：小明认真地写作业。'
                                    : '例句：请用「${widget.word.word}」造句。',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF7A726A),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              '来自 语文三上 · 第一课',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFA89F95),
                              ),
                            ),
                          ] else ...[
                            const SizedBox(height: 16),
                            const Text(
                              '看拼音，想想这个词',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFFA89F95),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              _py.isEmpty ? widget.word.word : _py,
                              style: const TextStyle(
                                color: Color(0xFF3F7DF6),
                                fontSize: 30,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              widget.word.definition.isEmpty
                                  ? _meaning
                                  : widget.word.definition,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF5D5853),
                              ),
                            ),
                            const SizedBox(height: 30),
                            const Text(
                              '点击卡片查看答案',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFFA89F95),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _RateButton(
                        title: '记得',
                        subtitle: '间隔 ×2 → 7 天',
                        bg: const Color(0xFFDFF6EC),
                        border: const Color(0xFF2FB98A),
                        fg: const Color(0xFF219A72),
                        onTap: _rate,
                      ),
                      const SizedBox(width: 10),
                      _RateButton(
                        title: '模糊',
                        subtitle: '间隔不变 → 3 天',
                        bg: const Color(0xFFFFF2D9),
                        border: const Color(0xFFFFB23F),
                        fg: const Color(0xFFE08E12),
                        onTap: _rate,
                      ),
                      const SizedBox(width: 10),
                      _RateButton(
                        title: '忘了',
                        subtitle: '回到 day 0',
                        bg: const Color(0xFFFFE9E4),
                        border: const Color(0xFFFF7A66),
                        fg: const Color(0xFFFF7A66),
                        onTap: _rate,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.volume_up_outlined,
                              color: Color(0xFFE08E12),
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              '听写模式',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                '听发音写出对应的词',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFA89F95),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3ECE3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  _VoiceChip(
                                    label: '英音',
                                    active: _voice == '英音',
                                    onTap: () => setState(() => _voice = '英音'),
                                  ),
                                  _VoiceChip(
                                    label: '美音',
                                    active: _voice == '美音',
                                    onTap: () => setState(() => _voice = '美音'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: widget.onSpeak == null
                                  ? null
                                  : () => widget.onSpeak!(widget.word.word),
                              child: Container(
                              width: 64,
                              height: 64,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: Color(0xFF3F7DF6),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.volume_up,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            ),
                            const SizedBox(width: 22),
                            Column(
                              children: [
                                GestureDetector(
                                  onTap: widget.onSpeak == null
                                      ? null
                                      : () => widget.onSpeak!(widget.word.word),
                                  child: Container(
                                  height: 40,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 22,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(0xFF3F7DF6),
                                      width: 2,
                                    ),
                                  ),
                                  child: const Text(
                                    '再听一次',
                                    style: TextStyle(
                                      color: Color(0xFF3F7DF6),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  '播放发音',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFFA89F95),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: 96,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8F0),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFE3D6C6),
                              width: 2,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: const Color(0xFFE3D6C6),
                                  ),
                                ),
                                child: Text(
                                  _written,
                                  style: const TextStyle(fontSize: 44),
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Text(
                                '手写 / 拼写输入区',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFA89F95),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => setState(() => _written = ''),
                              child: Container(
                                width: 90,
                                height: 46,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(23),
                                  border: Border.all(
                                    color: const Color(0xFFF0E6DA),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Text(
                                  '清除',
                                  style: TextStyle(
                                    color: Color(0xFF7A726A),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: GestureDetector(
                                onTap: _rate,
                                child: Container(
                                  height: 46,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3F7DF6),
                                    borderRadius: BorderRadius.circular(23),
                                  ),
                                  child: const Text(
                                    '提交',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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
}

class _Seg extends StatelessWidget {
  const _Seg({required this.label, this.active = false});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: active ? const Color(0xFF3F7DF6) : const Color(0xFF7A726A),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _RateButton extends StatelessWidget {
  const _RateButton({
    required this.title,
    required this.subtitle,
    required this.bg,
    required this.border,
    required this.fg,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Color bg;
  final Color border;
  final Color fg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: fg,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 10, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceChip extends StatelessWidget {
  const _VoiceChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? const Color(0xFF3F7DF6) : const Color(0xFF7A726A),
          ),
        ),
      ),
    );
  }
}
