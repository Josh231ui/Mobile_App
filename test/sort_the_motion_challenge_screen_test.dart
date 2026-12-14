import 'package:accellab/screens/session_challenge_screen.dart';
import 'package:accellab/screens/sort_the_motion_challenge_screen.dart';
import 'package:accellab/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Session 2 Level 1 is the old Choose the Lane and advances to 2',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    state.animation = false;
    addTearDown(state.dispose);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(home: SessionChallengeScreen(sessionId: 2)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LEVEL 1'), findsOneWidget);
    expect(find.text('READY TO RACE?'), findsOneWidget);
    expect(find.text('START CHALLENGE'), findsOneWidget);
    expect(find.text('GIVEN EXAMPLES'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('START CHALLENGE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('START CHALLENGE'));
    await tester.pump();

    const answers = [
      'SPEED',
      'VELOCITY',
      'ACCELERATION',
      'ACCELERATION',
      'VELOCITY',
      'ACCELERATION',
      'SPEED',
      'ACCELERATION',
    ];

    for (var i = 0; i < answers.length; i++) {
      // Lane names also appear in the REMEMBER legend, so target the button.
      final option = find.widgetWithText(InkWell, answers[i]);
      await tester.ensureVisible(option);
      await tester.pump();
      await tester.tap(option);
      await tester.pumpAndSettle();

      final nextLabel =
          i == answers.length - 1 ? 'FINISH CHALLENGE' : 'NEXT QUESTION';
      final next = find.text(nextLabel);
      // The next button sits below the explanation, outside the lazy viewport.
      await tester.dragUntilVisible(
        next,
        find.byType(ListView).first,
        const Offset(0, -160),
      );
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
    }

    await tester.pumpAndSettle();

    final nextLevel = find.text('NEXT: LEVEL 2');
    await tester.dragUntilVisible(
      nextLevel,
      find.byType(ListView).first,
      const Offset(0, -160),
    );
    await tester.pumpAndSettle();

    expect(find.text('PERFECT LANES!'), findsOneWidget);
    expect(nextLevel, findsOneWidget);
    expect(state.challengesDone, 1);

    await tester.tap(find.text('NEXT: LEVEL 2'));
    await tester.pumpAndSettle();

    expect(find.text('GIVEN EXAMPLES'), findsOneWidget);
    expect(find.text('LEVEL 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Level 2 keeps Sort the Motion and fits phone and landscape',
      (tester) async {
    final state = AppState();
    addTearDown(state.dispose);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(
          home: SortTheMotionChallengeScreen(startAtLevelTwo: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GIVEN EXAMPLES'), findsOneWidget);
    expect(find.text('SPEED'), findsWidgets);
    expect(find.text('VELOCITY'), findsWidgets);
    expect(find.text('LEVEL 2'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(800, 360));
    await tester.pumpAndSettle();

    expect(find.text('GIVEN EXAMPLES'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Level 2 uses Tagalog labels without overflowing',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    state.tagalog = true;
    addTearDown(state.dispose);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(
          home: SortTheMotionChallengeScreen(startAtLevelTwo: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MGA HALIMBAWA'), findsOneWidget);
    expect(find.text('BILIS'), findsWidgets);
    expect(find.text('BELOSIDAD'), findsWidgets);
    expect(find.text('I-drop ang mga halimbawa rito'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Level 2 accepts correct drops and rejects wrong ones',
      (tester) async {
    final state = AppState();
    addTearDown(state.dispose);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(
          home: SortTheMotionChallengeScreen(startAtLevelTwo: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final speedZone = find.byType(DragTarget<int>).first;
    final velocityZone = find.byType(DragTarget<int>).last;
    final car = find.text('A car travels at 60 km/h.');

    // A speed example dropped into VELOCITY should bounce back.
    await tester.dragFrom(
      tester.getCenter(car),
      tester.getCenter(velocityZone) - tester.getCenter(car),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('0/6'), findsOneWidget);
    expect(
      find.text('No direction word? Then it is speed. Try again!'),
      findsOneWidget,
    );
    expect(car, findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // The same card dropped into SPEED should stay and award a star.
    await tester.dragFrom(
      tester.getCenter(car),
      tester.getCenter(speedZone) - tester.getCenter(car),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('1/6'), findsOneWidget);
    expect(find.text('Speed: how fast only.'), findsOneWidget);
    expect(
      find.descendant(
        of: speedZone,
        matching: find.text('A car travels at 60 km/h.'),
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('Levels 2 and 3 complete and record scores', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    addTearDown(state.dispose);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(
          home: SortTheMotionChallengeScreen(startAtLevelTwo: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final speedZone = find.byType(DragTarget<int>).first;
    final velocityZone = find.byType(DragTarget<int>).last;

    Future<void> sort(String text, {required bool speed}) async {
      final card = find.text(text);
      final zone = speed ? speedZone : velocityZone;
      final from = tester.getCenter(card);
      final to = tester.getCenter(zone);
      await tester.dragFrom(from, to - from);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 220));
    }

    await sort('A car travels at 60 km/h.', speed: true);
    await sort('A motorcycle moves at 40 km/h north.', speed: false);
    await sort('A runner moves at 5 m/s.', speed: true);
    await sort('A bicycle travels at 10 m/s east.', speed: false);
    await sort('A bus moves at 80 km/h.', speed: true);
    await sort('A car moves at 30 km/h west.', speed: false);

    expect(find.text('6/6'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('SORTED!'), findsOneWidget);
    expect(find.text('6 / 6 STARS'), findsOneWidget);
    expect(find.text('PLAY AGAIN'), findsOneWidget);
    expect(find.text('NEXT: LEVEL 3'), findsOneWidget);
    expect(state.challengesDone, 1);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('NEXT: LEVEL 3'));
    await tester.pumpAndSettle();

    expect(find.text('LEVEL 3'), findsOneWidget);
    expect(
      find.text('Speed tells us how fast an object moves.'),
      findsOneWidget,
    );

    Future<void> answerLevelThree(int cardIndex, bool answer) async {
      final target = find.text(answer ? 'TRUE' : 'FALSE').at(cardIndex);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await answerLevelThree(0, true);
    await answerLevelThree(1, false);
    await answerLevelThree(2, true);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('LEVEL 3 COMPLETE!'), findsOneWidget);
    expect(find.text('3 / 3 CORRECT'), findsOneWidget);
    expect(find.text('NEXT: SESSION QUIZ'), findsOneWidget);
    expect(state.challengesDone, 2);
    expect(tester.takeException(), isNull);
  });
}
