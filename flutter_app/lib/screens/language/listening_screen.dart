import 'package:flutter/material.dart';

class ListeningScreen extends StatefulWidget {
  const ListeningScreen({super.key, this.onSpeak});

  final Future<void> Function(String text)? onSpeak;

  @override
  State<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends State<ListeningScreen> {
  String _mode = '短对话理解';
  String _speed = '1.0x';
  String _choice = 'A';
  bool _playing = true;
  final _answerController = TextEditingController(text: 'library');

  static const _modes = ['单词听写', '句子理解', '短对话理解', '短文理解', '跟读模仿'];
  static const _wave = [
    10, 18, 26, 14, 30, 22, 12, 28, 20, 34, 16, 24, 30, 18, 10, 22, 26, 14, 20,
    12, 24, 16, 28, 10, 18, 22, 14, 26, 12, 20, 16, 10, 14, 8,
  ];
  static const _history = [40, 55, 50, 62, 60, 70, 82];

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  ),
                  const Expanded(
                    child: Text(
                      '英语听力训练',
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
            const Text(
              'Unit 1 · 难度 Lv.2 · 85 WPM',
              style: TextStyle(fontSize: 13, color: Color(0xFF7A726A)),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final mode in _modes)
                          Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: GestureDetector(
                              onTap: () => setState(() => _mode = mode),
                              child: Container(
                                height: 32,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _mode == mode
                                      ? const Color(0xFF3F7DF6)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: _mode == mode
                                        ? const Color(0xFF3F7DF6)
                                        : const Color(0xFFF0E6DA),
                                  ),
                                ),
                                child: Text(
                                  mode,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: _mode == mode
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: _mode == mode
                                        ? Colors.white
                                        : const Color(0xFF5D5853),
                                  ),
                                ),
                              ),
                            ),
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
                      children: [
                        const Row(
                          children: [
                            Expanded(
                              child: Text(
                                '短对话 · Tom and Lucy',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _Pill(label: '0:18'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 44,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              for (var i = 0; i < _wave.length; i++)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 1,
                                    ),
                                    child: Container(
                                      height: _wave[i].toDouble(),
                                      decoration: BoxDecoration(
                                        color: i < 14
                                            ? const Color(0xFF3F7DF6)
                                            : const Color(0xFFC9DBFB),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Row(
                          children: [
                            Text(
                              '0:07',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFFA89F95),
                              ),
                            ),
                            Spacer(),
                            Text(
                              '0:18',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFFA89F95),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () async {
                                setState(() => _playing = !_playing);
                                final speak = widget.onSpeak;
                                if (_playing && speak != null) {
                                  await speak(
                                    'Tom is going to the library with Lucy.',
                                  );
                                }
                              },
                              child: Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF3F7DF6),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _playing ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _playing ? '播放中' : '已暂停',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF7A726A),
                              ),
                            ),
                            const Spacer(),
                            const Text(
                              '语速',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF7A726A),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3ECE3),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  _SpeedChip(
                                    label: '0.75x',
                                    active: _speed == '0.75x',
                                    onTap: () =>
                                        setState(() => _speed = '0.75x'),
                                  ),
                                  _SpeedChip(
                                    label: '1.0x',
                                    active: _speed == '1.0x',
                                    onTap: () => setState(() => _speed = '1.0x'),
                                  ),
                                ],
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
                        const _StatusPill(
                          label: '理解题 1/2',
                          bg: Color(0xFFFFE9E4),
                          fg: Color(0xFFFF7A66),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Where is Tom going?',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        _Option(
                          letter: 'A',
                          text: 'To the library.',
                          selected: _choice == 'A',
                          onTap: () => setState(() => _choice = 'A'),
                        ),
                        _Option(
                          letter: 'B',
                          text: 'To the park.',
                          selected: _choice == 'B',
                          onTap: () => setState(() => _choice = 'B'),
                        ),
                        _Option(
                          letter: 'C',
                          text: 'To the zoo.',
                          selected: _choice == 'C',
                          onTap: () => setState(() => _choice = 'C'),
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
                            _StatusPill(
                              label: '听写题',
                              bg: Color(0xFFFFF2D9),
                              fg: Color(0xFFE08E12),
                            ),
                            Spacer(),
                            Icon(
                              Icons.volume_up_outlined,
                              color: Color(0xFFE08E12),
                              size: 18,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Write down the word you hear:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _answerController,
                                decoration: InputDecoration(
                                  isDense: true,
                                  filled: true,
                                  fillColor: const Color(0xFFFFF8F0),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFF0E6DA),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 100,
                              height: 42,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFF3F7DF6),
                                borderRadius: BorderRadius.circular(21),
                              ),
                              child: const Text(
                                '提交',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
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
                      children: [
                        const Row(
                          children: [
                            Expanded(
                              child: Text(
                                '听力历史正确率',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '正确率 > 90% 自动升级',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFFA89F95),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            SizedBox(
                              height: 32,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  for (var i = 0; i < _history.length; i++)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 10),
                                      child: Container(
                                        width: 18,
                                        height: (_history[i] * 0.36)
                                            .roundToDouble(),
                                        decoration: BoxDecoration(
                                          color: i == _history.length - 1
                                              ? const Color(0xFF2FB98A)
                                              : const Color(0xFFC9DBFB),
                                          borderRadius:
                                              BorderRadius.circular(5),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            const Text(
                              '本周 92%',
                              style: TextStyle(
                                color: Color(0xFF2FB98A),
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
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
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE7F0FF),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF3F7DF6),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.bg,
    required this.fg,
  });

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
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SpeedChip extends StatelessWidget {
  const _SpeedChip({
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
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: active ? const Color(0xFF3F7DF6) : const Color(0xFF7A726A),
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.letter,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE7F0FF) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? const Color(0xFF3F7DF6)
                  : const Color(0xFFF0E6DA),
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
                      ? const Color(0xFF3F7DF6)
                      : const Color(0xFFF3ECE3),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : const Color(0xFF7A726A),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
