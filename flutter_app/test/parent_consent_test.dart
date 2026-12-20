import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/main.dart';
import 'package:k12_student/screens/auth/parent_consent_screen.dart';

Future<void> _phoneSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('parent consent screen matches prototype copy', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(
        home: ParentConsentScreen(),
      ),
    );

    expect(find.text('家长授权'), findsOneWidget);
    expect(find.text('请爸爸妈妈来确认一下'), findsOneWidget);
    expect(find.textContaining('未满 14 周岁'), findsOneWidget);
    expect(find.text('家长手机号'), findsOneWidget);
    expect(find.text('短信验证码'), findsOneWidget);
    expect(find.text('家长同意以下内容'), findsOneWidget);
    expect(find.text('收集学习记录，用于个性化辅导'), findsOneWidget);
    expect(find.text('上课时使用语音，录音仅用于识别回答'), findsOneWidget);
    expect(find.text('学习内容经过适龄安全检查'), findsOneWidget);
    expect(find.text('可随时在设置中查看或撤回授权'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('家长同意并继续'), findsOneWidget);
    expect(find.text('稍后再说'), findsOneWidget);
  });

  testWidgets('parent must check all consents before continuing', (tester) async {
    var consented = false;
    await _phoneSurface(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: ParentConsentScreen(
          onConsented: () {
            consented = true;
          },
        ),
      ),
    );

    await tester.enterText(find.byKey(const Key('consent-code')), '123456');
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('家长同意并继续'));
    await tester.pumpAndSettle();
    expect(consented, isFalse);
    expect(find.text('请勾选全部授权内容'), findsOneWidget);

    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(Key('consent-item-$i')));
      await tester.pump();
    }
    await tester.tap(find.text('家长同意并继续'));
    await tester.pumpAndSettle();
    expect(consented, isTrue);
  });

  testWidgets('login success opens parent consent before home', (tester) async {
    await _phoneSurface(tester);
    await tester.pumpWidget(const K12StudentApp());

    await tester.enterText(find.byKey(const Key('login-account')), '13800138000');
    await tester.enterText(find.byKey(const Key('login-code')), '123456');
    await tester.ensureVisible(find.byKey(const Key('login-agree')));
    await tester.tap(find.byKey(const Key('login-agree')));
    await tester.pump();
    await tester.ensureVisible(find.text('登录 / 注册'));
    await tester.tap(find.text('登录 / 注册'));
    await tester.pumpAndSettle();

    expect(find.text('请爸爸妈妈来确认一下'), findsOneWidget);
    expect(find.text('选择教材'), findsNothing);
  });
}
