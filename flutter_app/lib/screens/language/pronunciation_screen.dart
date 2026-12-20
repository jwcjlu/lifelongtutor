import 'package:flutter/material.dart';

class PronunciationScreen extends StatefulWidget {
  const PronunciationScreen({
    super.key,
    this.onSpeak,
    this.onListen,
  });

  final Future<void> Function(String text)? onSpeak;
  final Future<String> Function()? onListen;

  @override
  State<PronunciationScreen> createState() => _PronunciationScreenState();
}

class _PronunciationScreenState extends State<PronunciationScreen> {
  bool _recording = false;
  String _choice = '认真';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  ),
                  const Expanded(
                    child: Text(
                      '发音评测与语境运用',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.mic_none, color: Color(0xFFFF7A66), size: 18),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '英语发音评测',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _Pill(
                              label: '英语专属',
                              bg: Color(0xFFFFE9E4),
                              fg: Color(0xFFFF7A66),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F0FF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '标准发音',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFFA89F95),
                                      ),
                                    ),
                                    Text(
                                      'example',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF3F7DF6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Flexible(
                                child: Container(
                                height: 28,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFF3F7DF6),
                                    width: 1.5,
                                  ),
                                ),
                                child: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                  children: [
                                    Text(
                                      '慢速播放',
                                      style: TextStyle(
                                        color: Color(0xFF3F7DF6),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      '0.75x',
                                      style: TextStyle(
                                        color: Color(0xFF3F7DF6),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                ),
                              ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: widget.onSpeak == null
                                    ? null
                                    : () => widget.onSpeak!('apple'),
                                child: Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF3F7DF6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.volume_up,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        GestureDetector(
                          onTap: () async {
                            setState(() => _recording = !_recording);
                            final listen = widget.onListen;
                            if (_recording && listen != null) {
                              await listen();
                              if (mounted) {
                                setState(() => _recording = false);
                              }
                            }
                          },
                          child: Column(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _recording
                                      ? const Color(0xFFE85D49)
                                      : const Color(0xFFFF7A66),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.mic,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _recording ? '录音中… 再按一次结束' : '按住录音',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF7A726A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8F0),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Column(
                            children: [
                              _IpaRow(
                                label: '标准',
                                ipa: '/ɪɡˈzæm.pəl/',
                                note: '标准 æ',
                                noteColor: Color(0xFF2FB98A),
                              ),
                              Divider(height: 1, color: Color(0xFFF0E6DA)),
                              _IpaRow(
                                label: '你说',
                                ipa: '/ɪɡˈz ɑː m.pəl/',
                                note: '你说 ɑː',
                                noteColor: Color(0xFFFF7A66),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          children: [
                            Text(
                              '相似度',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF7A726A),
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.star, color: Color(0xFFFFB23F), size: 18),
                            Icon(Icons.star, color: Color(0xFFFFB23F), size: 18),
                            Icon(Icons.star, color: Color(0xFFFFB23F), size: 18),
                            Icon(Icons.star, color: Color(0xFFFFB23F), size: 18),
                            Icon(Icons.star, color: Color(0xFFE3D6C6), size: 18),
                            Spacer(),
                            Text(
                              '85%',
                              style: TextStyle(
                                color: Color(0xFFE08E12),
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const _Pill(
                              label: '提示：注意 æ vs ɑː',
                              bg: Color(0xFFFFF2D9),
                              fg: Color(0xFFE08E12),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => setState(() => _recording = false),
                              child: Container(
                                height: 34,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 18),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(17),
                                  border: Border.all(
                                    color: const Color(0xFF3F7DF6),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Text(
                                  '再试一次',
                                  style: TextStyle(
                                    color: Color(0xFF3F7DF6),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              color: Color(0xFF8B6CF0),
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '语文语境运用',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _Pill(
                              label: '语文专属',
                              bg: Color(0xFFEEE9FF),
                              fg: Color(0xFF8B6CF0),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '选择合适的词语填空：',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF7A726A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8F0),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text.rich(
                            TextSpan(
                              text: '小明 ',
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                              ),
                              children: [
                                TextSpan(
                                  text: _choice,
                                  style: const TextStyle(
                                    color: Color(0xFF8B6CF0),
                                    decoration: TextDecoration.underline,
                                    decorationStyle: TextDecorationStyle.dashed,
                                  ),
                                ),
                                const TextSpan(text: ' 地完成了作业。'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _Choice(
                          index: '1',
                          word: '认真',
                          selected: _choice == '认真',
                          onTap: () => setState(() => _choice = '认真'),
                        ),
                        const SizedBox(height: 8),
                        _Choice(
                          index: '2',
                          word: '认识',
                          selected: _choice == '认识',
                          onTap: () => setState(() => _choice = '认识'),
                        ),
                        const SizedBox(height: 8),
                        _Choice(
                          index: '3',
                          word: '真实',
                          selected: _choice == '真实',
                          onTap: () => setState(() => _choice = '真实'),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text(
                              '或：',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF7A726A),
                              ),
                            ),
                            Container(
                              height: 40,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 22),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFF8B6CF0),
                                  width: 1.5,
                                ),
                              ),
                              child: const Text(
                                '自己造句',
                                style: TextStyle(
                                  color: Color(0xFF8B6CF0),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3F7DF6),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  '提交答案',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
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

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _IpaRow extends StatelessWidget {
  const _IpaRow({
    required this.label,
    required this.ipa,
    required this.note,
    required this.noteColor,
  });

  final String label;
  final String ipa;
  final String note;
  final Color noteColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF7A726A)),
            ),
          ),
          Expanded(
            child: Text(
              ipa,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ),
          Text(
            note,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: noteColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.index,
    required this.word,
    required this.selected,
    required this.onTap,
  });

  final String index;
  final String word;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEEE9FF) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? const Color(0xFF8B6CF0) : const Color(0xFFF0E6DA),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF8B6CF0)
                    : const Color(0xFFF3ECE3),
                shape: BoxShape.circle,
              ),
              child: Text(
                index,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : const Color(0xFF7A726A),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                word,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (selected)
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFF8B6CF0),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 12),
              ),
          ],
        ),
      ),
    );
  }
}
