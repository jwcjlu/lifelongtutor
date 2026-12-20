import 'package:flutter/material.dart';

typedef LoginCodeSender = Future<String> Function(String account, String channel);
typedef LoginVerifier = Future<void> Function(String account, String code);

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.onLoggedIn,
    this.sendCode,
    this.verifyLogin,
  });

  final void Function(String account)? onLoggedIn;
  final LoginCodeSender? sendCode;
  final LoginVerifier? verifyLogin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _accountController = TextEditingController();
  final _codeController = TextEditingController();
  bool _phoneTab = true;
  bool _agreed = false;
  String? _error;

  static const _bg = Color(0xFFFFF8F0);
  static const _blue = Color(0xFF3F7DF6);
  static const _ink = Color(0xFF2E2A26);
  static const _sub = Color(0xFF7A726A);
  static const _faint = Color(0xFFA89F95);

  @override
  void dispose() {
    _accountController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final account = _accountController.text.trim();
    if (account.isEmpty) {
      setState(() => _error = '请先填写账号');
      return;
    }
    final sender = widget.sendCode;
    if (sender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('验证码已发送（示例）')),
      );
      return;
    }
    try {
      final preview = await sender(account, _phoneTab ? 'phone' : 'email');
      if (!mounted) {
        return;
      }
      setState(() => _error = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            preview.isEmpty ? '验证码已发送' : '验证码已发送：$preview',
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
    if (!_agreed) {
      setState(() => _error = '请先同意用户协议和隐私政策');
      return;
    }
    final account = _accountController.text.trim();
    final code = _codeController.text.trim();
    if (account.isEmpty || code.isEmpty) {
      setState(() => _error = '请填写账号和验证码');
      return;
    }
    final verify = widget.verifyLogin;
    if (verify != null) {
      try {
        await verify(account, code);
      } catch (_) {
        if (mounted) {
          setState(() => _error = '验证码不正确');
        }
        return;
      }
    }
    setState(() => _error = null);
    widget.onLoggedIn?.call(account);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
          children: [
            const Center(
              child: CircleAvatar(
                radius: 70,
                backgroundColor: Color(0xFFFFE9E4),
                child: Icon(Icons.face_rounded, size: 72, color: Color(0xFFFF7A66)),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              '知学小伴',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 40,
                letterSpacing: 2,
                color: _ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '和 AI 老师一起，每天进步一点点',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: _sub),
            ),
            const SizedBox(height: 30),
            Container(
              height: 48,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF3ECE3),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  _TabButton(
                    label: '手机号登录',
                    selected: _phoneTab,
                    onTap: () => setState(() => _phoneTab = true),
                  ),
                  _TabButton(
                    label: '邮箱登录',
                    selected: !_phoneTab,
                    onTap: () => setState(() => _phoneTab = false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('login-account'),
              controller: _accountController,
              keyboardType:
                  _phoneTab ? TextInputType.phone : TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: _phoneTab ? '请输入家长手机号' : '请输入家长邮箱',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: Icon(
                  _phoneTab ? Icons.phone_outlined : Icons.email_outlined,
                  color: _faint,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFF0E6DA)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('login-code'),
              controller: _codeController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: '请输入验证码',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.shield_outlined, color: _faint),
                suffixIcon: TextButton(
                  onPressed: _sendCode,
                  child: const Text('获取验证码'),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFF0E6DA)),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  key: const Key('login-agree'),
                  onTap: () => setState(() => _agreed = !_agreed),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: _agreed ? _blue : Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _agreed ? _blue : _faint),
                    ),
                    child: _agreed
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    '我已阅读并同意《用户协议》和《隐私政策》，未满 14 周岁需由家长同意',
                    style: TextStyle(fontSize: 13, color: _sub, height: 1.5),
                  ),
                ),
              ],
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
                  backgroundColor: _blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _submit,
                child: const Text('登录 / 注册', style: TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF2D9),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '未成年人保护',
                    style: TextStyle(
                      color: Color(0xFFE08E12),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    '小朋友的账号由家长创建和管理。登录后需要家长完成授权，才能开始学习。',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF7A5A2A),
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const Text(
              '遇到问题？请爸爸妈妈帮忙',
              textAlign: TextAlign.center,
              style: TextStyle(color: _faint, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: selected ? const Color(0xFF3F7DF6) : const Color(0xFF7A726A),
            ),
          ),
        ),
      ),
    );
  }
}
