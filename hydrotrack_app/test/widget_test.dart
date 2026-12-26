// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hydrotrack_app/models/app_state.dart';
import 'package:hydrotrack_app/screens/history_screen.dart';
import 'package:hydrotrack_app/screens/main_shell.dart';
import 'package:hydrotrack_app/widgets/hydration_pet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test(
    'logging, editing, and deleting update pet reactions and progress',
    () async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState()..dailyGoal = 1000;
      final now = DateTime.now();
      state.entries.add(
        HydrationEntry(
          id: 'existing',
          ml: 800,
          label: 'Existing water',
          time: now,
        ),
      );

      await state.addEntry(200, 'Campus Glass');
      expect(state.todayTotal, 1000);
      expect(state.petReactionVersion, 1);
      expect(state.goalCelebrationVersion, 1);
      expect(state.petStage, 3);
      expect((await SharedPreferences.getInstance()).getInt('petStage'), 3);

      final logged = state.entries.last;
      await state.editEntry(logged.id, 100);
      expect(state.todayTotal, 900);
      expect(state.petReactionVersion, 1);

      await state.deleteEntry(logged.id);
      expect(state.todayTotal, 800);
      expect(state.petStage, 3);

      await state.addEntry(200, 'Second glass');
      expect(state.todayTotal, 1000);
      expect(state.petReactionVersion, 2);
      expect(state.goalCelebrationVersion, 1);
    },
  );

  testWidgets('pet mood follows hydration progress and evolution stage', (
    tester,
  ) async {
    HydrationPet pet({
      required double progress,
      required int stage,
      int reaction = 0,
      int celebration = 0,
      int evolution = 0,
    }) {
      return HydrationPet(
        progress: progress,
        stage: stage,
        reactionVersion: reaction,
        goalCelebrationVersion: celebration,
        evolutionVersion: evolution,
        accessory: 'Bubble Cap',
        width: 160,
        height: 150,
      );
    }

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: pet(progress: .2, stage: 1))),
    );
    expect(
      find.bySemanticsLabel('Pip is sleepy, evolution stage 1'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: pet(progress: .4, stage: 1))),
    );
    expect(
      find.bySemanticsLabel('Pip is waking up, evolution stage 1'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: pet(progress: .8, stage: 2))),
    );
    expect(
      find.bySemanticsLabel('Pip is happy, evolution stage 2'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: pet(
            progress: 1,
            stage: 3,
            reaction: 1,
            celebration: 1,
            evolution: 1,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.bySemanticsLabel('Pip is celebrating, evolution stage 3'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('quick log uses shared records and links to the full log page', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: MainShell()),
      ),
    );

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Quick Log'), findsOneWidget);
    await tester.tap(find.text('+150 ml'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(state.todayTotal, 150);
    expect(state.petReactionVersion, 1);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.ensureVisible(find.text('Open Full Log'));
    await tester.tap(find.text('Open Full Log'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Water Logging'), findsOneWidget);
    expect(find.textContaining('150 ml / 2000 ml'), findsOneWidget);
  });

  testWidgets('history header has no reports button', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: AppState(),
        child: const MaterialApp(home: HistoryScreen()),
      ),
    );
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Reports'), findsNothing);
  });
}
