import 'package:flutter/material.dart';

typedef ConsentCodeSender = Future<String> Function();
typedef ConsentVerifier = Future<void> Function(String code);

class ParentConsentScreen extends StatefulWidget {
  const ParentConsentScreen({
    super.key,
    this.maskedPhone = '138 **** 6621',
    this.onConsented,
    this.onLater,
    this.sendCode,
    this.verifyConsent,
  });

  final String maskedPhone;
  final VoidCallback? onConsented;
  final VoidCallback? onLater;
  final ConsentCodeSender? sendCode;
  final ConsentVerifier? verifyConsent;

  @override
  State<ParentConsentScreen> createState() => _ParentConsentScreenState();
}

class _ParentConsentScreenState extends State<ParentConsentScreen> {
  static const _items = [
    '收集学习记录，用于个性化辅导',
    '上课时使用语音，录音仅用于识别回答',
    '学习内容经过适龄安全检查',
    '可随时在设置中查看或撤回授权',
  ];

  final _codeController = TextEditingController();
  final _checked = List<bool>.filled(4, false);
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final sender = widget.sendCode;
    if (sender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('验证码已重新发送（示例）')),
      );
      return;
    }
    try {
      final preview = await sender();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            preview.isEmpty ? '验证码已重新发送' : '验证码已重新发送：$preview',
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _error = '验证码发送失败，请稍后再试');
      }
    }
  }

  Future<void> _submit() async {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      setState(() => _error = '请输入 6 位验证码');
      return;
    }
    if (_checked.any((item) => !item)) {
      setState(() => _error = '请勾选全部授权内容');
      return;
    }
    final verify = widget.verifyConsent;
    if (verify != null) {
      try {
        await verify(code);
      } catch (_) {
        if (mounted) {
          setState(() => _error = '验证码不正确');
        }
        return;
      }
    }
    setState(() => _error = null);
    widget.onConsented?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text('家长授权'),
        backgroundColor: const Color(0xFFFFF8F0),
        foregroundColor: const Color(0xFF2E2A26),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        children: [
          Center(
            child: Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: Color(0xFFDFF6EC),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shield_outlined,
                size: 44,
                color: Color(0xFF2FB98A),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            '请爸爸妈妈来确认一下',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2E2A26),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            '小明未满 14 周岁，按照未成年人保护要求，需要家长同意后才能使用学习功能。',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Color(0xFF7A726A),
            ),
          ),
          const SizedBox(height: 24),
          const Text('家长手机号', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextFormField(
            readOnly: true,
            initialValue: widget.maskedPhone,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFFA89F95)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFF0E6DA)),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('短信验证码', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            key: const Key('consent-code'),
            controller: _codeController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '6 位验证码',
              filled: true,
              fillColor: Colors.white,
              suffixIcon: TextButton(
                onPressed: _sendCode,
                child: const Text('重新发送 48s'),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFF0E6DA)),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '家长同意以下内容',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < _items.length; i++)
                  InkWell(
                    key: Key('consent-item-$i'),
                    onTap: () => setState(() => _checked[i] = !_checked[i]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: _checked[i]
                                  ? const Color(0xFF2FB98A)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: _checked[i]
                                    ? const Color(0xFF2FB98A)
                                    : const Color(0xFFA89F95),
                              ),
                            ),
                            child: _checked[i]
                                ? const Icon(Icons.check, size: 16, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(_items[i])),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Color(0xFFF0524A))),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2FB98A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _submit,
              child: const Text('家长同意并继续', style: TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(height: 18),
          TextButton(
            onPressed: widget.onLater,
            child: const Text(
              '稍后再说',
              style: TextStyle(color: Color(0xFF7A726A), fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
