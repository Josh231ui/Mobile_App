import 'package:accellab/screens/online_screens.dart';
import 'package:accellab/screens/settings_screen.dart';
import 'package:accellab/screens/shell.dart';
import 'package:accellab/services/online_service.dart';
import 'package:accellab/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() => OnlineService.I.syncOfflineMode(false));

  test('offline mode persists on the device and syncs to OnlineService',
      () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    addTearDown(state.dispose);

    expect(state.offlineMode, isFalse);
    expect(OnlineService.I.offlineMode, isFalse);

    state.setOfflineMode(true);
    await Future<void>.delayed(Duration.zero);
    expect(state.offlineMode, isTrue);
    expect(OnlineService.I.offlineMode, isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('offlineMode'), isTrue);

    final restored = AppState();
    await restored.load();
    addTearDown(restored.dispose);
    expect(restored.offlineMode, isTrue);
    expect(OnlineService.I.offlineMode, isTrue);
  });

  test('offline mode keeps class and score sync off', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    addTearDown(state.dispose);
    state.setOfflineMode(true);

    expect(await OnlineService.I.joinClass('QU494', 'Test Learner'), isNull);
    expect(await OnlineService.I.teacherSessionOk(), isFalse);
    expect(await OnlineService.I.myClasses(), isEmpty);
    expect(await OnlineService.I.challengesForCode('QU494', 1), isEmpty);
    // Fire-and-forget report must be a quiet no-op while offline.
    await OnlineService.I.reportScore(
        sessionId: 1, kind: 'lesson', label: 'Lesson', score: 1, maxScore: 1);
  });

  testWidgets('Settings switches between Online and Offline mode',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    addTearDown(state.dispose);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.dragUntilVisible(
      find.text('App Mode'),
      find.byType(ListView).first,
      const Offset(0, -120),
    );
    await tester.pumpAndSettle();
    expect(find.text('App Mode'), findsOneWidget);
    expect(find.textContaining('Online mode:'), findsOneWidget);

    await tester.tap(find.text('Offline'));
    await tester.pumpAndSettle();
    expect(state.offlineMode, isTrue);
    expect(find.textContaining('Offline mode:'), findsOneWidget);
    expect(find.text('Class sync is paused'), findsOneWidget);

    await tester.tap(find.text('Online'));
    await tester.pumpAndSettle();
    expect(state.offlineMode, isFalse);
    expect(find.textContaining('Online mode:'), findsOneWidget);
  });

  testWidgets('Welcome offline option remembers Offline mode and opens app',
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
        child: const MaterialApp(home: WelcomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue offline (no class)'));
    await tester.tap(find.text('Continue offline (no class)'));
    await tester.pumpAndSettle();

    expect(state.offlineMode, isTrue);
    expect(find.byType(Shell), findsOneWidget);
  });
}
