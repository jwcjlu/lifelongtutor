import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k12_student/models/pet.dart';
import 'package:k12_student/screens/pets/pet_home_screen.dart';

void main() {
  test('parses pet collection payload', () {
    final collection = PetCollection.fromJson({
      'student_id': 'stu-1',
      'pet_food': 2,
      'pets': {
        'math': {
          'id': 'pet_1',
          'subject': 'math',
          'species': 'dragon',
          'name': '小火',
          'level': 1,
          'experience': 20,
          'stage': 'baby',
          'happiness': 58,
        }
      },
    });
    expect(collection.petFood, 2);
    expect(collection.pets['math']!.name, '小火');
    expect(collection.pets['math']!.happiness, 58);
  });

  testWidgets('pet home lists pets and can feed the math pet', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var fedSubject = '';
    await tester.pumpWidget(
      MaterialApp(
        home: PetHomeScreen(
          loadPets: () async => PetCollection.fromJson({
            'student_id': 'stu-1',
            'pet_food': 1,
            'pets': {
              'math': {
                'id': 'pet_1',
                'subject': 'math',
                'species': 'dragon',
                'name': '小火',
                'level': 1,
                'experience': 20,
                'stage': 'baby',
                'happiness': 58,
              }
            },
          }),
          feedPet: (subject) async {
            fedSubject = subject;
            return Pet.fromJson({
              'id': 'pet_1',
              'subject': 'math',
              'species': 'dragon',
              'name': '小火',
              'level': 1,
              'experience': 40,
              'stage': 'baby',
              'happiness': 66,
            });
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('小火'), findsWidgets);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.textContaining('食物'), findsWidgets);
    await tester.tap(find.textContaining('喂食'));
    await tester.pumpAndSettle();
    expect(fedSubject, 'math');
  });

  testWidgets('pet detail matches prototype stats looks and shop', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PetHomeScreen(
          loadPets: () async => PetCollection.fromJson({
            'student_id': 'stu-1',
            'pet_food': 3,
            'pets': {
              'math': {
                'id': 'pet_1',
                'subject': 'math',
                'species': 'dragon',
                'name': '小火',
                'level': 12,
                'experience': 120,
                'stage': 'teen',
                'happiness': 78,
              }
            },
          }),
          feedPet: (_) async => const Pet(
            id: 'pet_1',
            subject: 'math',
            species: 'dragon',
            name: '小火',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('宠物详情'), findsOneWidget);
    expect(find.text('小火 · 数学龙'), findsOneWidget);
    expect(find.text('Lv.12 · 少年期'), findsOneWidget);
    expect(find.text('点一点，小火会跳舞'), findsOneWidget);
    expect(find.text('经验值'), findsOneWidget);
    expect(find.text('开心值'), findsOneWidget);
    expect(find.textContaining('数学成就'), findsOneWidget);
    expect(find.text('外观收集'), findsOneWidget);
    expect(find.text('火焰色'), findsOneWidget);
    expect(find.text('星星花纹'), findsOneWidget);
    expect(find.text('彩虹色'), findsOneWidget);
    expect(find.text('宠物商店'), findsOneWidget);
    expect(find.text('眼镜'), findsOneWidget);
    expect(find.text('围巾'), findsOneWidget);
    expect(find.text('皇冠'), findsOneWidget);
    expect(find.text('星空龙'), findsOneWidget);
    expect(find.text('和小火玩'), findsOneWidget);
    expect(find.text('喂食 × 3'), findsOneWidget);
    expect(find.text('宠物只奖不罚：不学习也不会饿坏，学习了会更开心'), findsOneWidget);
  });
}
