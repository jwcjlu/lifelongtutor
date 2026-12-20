import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/main.dart';
import 'package:k12_student/screens/auth/login_screen.dart';

Future<void> _phoneSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('login screen matches prototype copy and tabs', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );

    expect(find.text('知学小伴'), findsOneWidget);
    expect(find.text('和 AI 老师一起，每天进步一点点'), findsOneWidget);
    expect(find.text('手机号登录'), findsOneWidget);
    expect(find.text('邮箱登录'), findsOneWidget);
    expect(find.text('请输入家长手机号'), findsOneWidget);
    expect(find.text('获取验证码'), findsOneWidget);
    expect(find.text('登录 / 注册'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('未成年人保护'), findsOneWidget);
    expect(find.text('遇到问题？请爸爸妈妈帮忙'), findsOneWidget);
  });

  testWidgets('login requires agreement then opens next step', (tester) async {
    var loggedIn = false;
    await _phoneSurface(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onLoggedIn: (_) {
            loggedIn = true;
          },
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('login-account')), '13800138000');
    await tester.enterText(find.byKey(const Key('login-code')), '123456');
    await tester.ensureVisible(find.text('登录 / 注册'));
    await tester.tap(find.text('登录 / 注册'));
    await tester.pumpAndSettle();
    expect(loggedIn, isFalse);
    expect(find.text('请先同意用户协议和隐私政策'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('login-agree')));
    await tester.tap(find.byKey(const Key('login-agree')));
    await tester.pump();
    await tester.ensureVisible(find.text('登录 / 注册'));
    await tester.tap(find.text('登录 / 注册'));
    await tester.pumpAndSettle();
    expect(loggedIn, isTrue);
  });

  testWidgets('login sends code and rejects a wrong verification code',
      (tester) async {
    var loggedIn = false;
    await _phoneSurface(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          sendCode: (account, channel) async {
            expect(account, '13800138000');
            expect(channel, 'phone');
            return '654321';
          },
          verifyLogin: (account, code) async {
            if (code != '654321') {
              throw Exception('bad code');
            }
          },
          onLoggedIn: (_) {
            loggedIn = true;
          },
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('login-account')), '13800138000');
    await tester.tap(find.text('获取验证码'));
    await tester.pumpAndSettle();
    expect(find.text('验证码已发送：654321'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-code')), '000000');
    await tester.ensureVisible(find.byKey(const Key('login-agree')));
    await tester.tap(find.byKey(const Key('login-agree')));
    await tester.pump();
    await tester.ensureVisible(find.text('登录 / 注册'));
    await tester.tap(find.text('登录 / 注册'));
    await tester.pumpAndSettle();
    expect(loggedIn, isFalse);
    expect(find.text('验证码不正确'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-code')), '654321');
    await tester.tap(find.text('登录 / 注册'));
    await tester.pumpAndSettle();
    expect(loggedIn, isTrue);
  });

  testWidgets('email tab switches account placeholder', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );

    await tester.tap(find.text('邮箱登录'));
    await tester.pump();
    expect(find.text('请输入家长邮箱'), findsOneWidget);
  });

  testWidgets('app starts on prototype login screen', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(const K12StudentApp());
    expect(find.text('知学小伴'), findsOneWidget);
    expect(find.text('登录 / 注册'), findsOneWidget);
  });
}
