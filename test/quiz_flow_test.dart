import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_builder_flutter/quiz_builder_flutter.dart';

import 'support/documents.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required QuizDocument quiz,
    required Future<QuizSubmitResult> Function(Map<String, Object?>) onSubmit,
    VoidCallback? onCompleted,
    VoidCallback? onSkip,
    VoidCallback? onQuizOutdated,
    VoidCallback? onExit,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizFlow(
            quiz: quiz,
            onSubmit: onSubmit,
            onCompleted: onCompleted ?? () {},
            onSkip: onSkip,
            onQuizOutdated: onQuizOutdated,
            onExit: onExit,
          ),
        ),
      ),
    );
  }

  final next = find.byKey(const ValueKey('quiz-next'));

  QuizDocument singleQuestion() => documentOf([
    {
      'type': 'single',
      'fieldKey': 'plan',
      'title': 'Plan?',
      'options': [
        {'key': 'free', 'label': 'Free'},
        {'key': 'pro', 'label': 'Pro'},
      ],
    },
  ]);

  testWidgets('an info step continues without an answer', (tester) async {
    await pump(
      tester,
      quiz: documentOf([
        {'type': 'info', 'title': 'Welcome', 'text': 'Hi'},
        {'type': 'info', 'title': 'Second'},
      ]),
      onSubmit: (_) async => const QuizAccepted(complete: true),
    );

    expect(find.text('Welcome'), findsOneWidget);
    expect(tester.widget<FilledButton>(next).onPressed, isNotNull);

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
  });

  testWidgets('a single choice requires a selection', (tester) async {
    await pump(
      tester,
      quiz: singleQuestion(),
      onSubmit: (_) async => const QuizAccepted(complete: true),
    );

    expect(tester.widget<FilledButton>(next).onPressed, isNull);

    await tester.tap(find.text('Free'));
    await tester.pump();
    expect(tester.widget<FilledButton>(next).onPressed, isNotNull);
  });

  testWidgets('an empty multiple choice blocks Next; deselecting re-blocks', (
    tester,
  ) async {
    await pump(
      tester,
      quiz: documentOf([
        {
          'type': 'multi',
          'fieldKey': 'topics',
          'title': 'Topics?',
          'options': [
            {'key': 'a', 'label': 'A'},
            {'key': 'b', 'label': 'B'},
          ],
        },
      ]),
      onSubmit: (_) async => const QuizAccepted(complete: true),
    );

    expect(tester.widget<FilledButton>(next).onPressed, isNull);

    await tester.tap(find.text('A'));
    await tester.pump();
    expect(tester.widget<FilledButton>(next).onPressed, isNotNull);

    await tester.tap(find.text('A'));
    await tester.pump();
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
  });

  testWidgets(
    'the finish submits the collected answers; an untouched slider sends '
    'its midpoint',
    (tester) async {
      Map<String, Object?>? sent;
      var completed = 0;
      await pump(
        tester,
        quiz: fullDocument(),
        onSubmit: (answers) async {
          sent = answers;
          return const QuizAccepted(complete: true);
        },
        onCompleted: () => completed++,
      );

      await tester.tap(next); // Info.
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pro'));
      await tester.pump();
      await tester.tap(next);
      await tester.pumpAndSettle();
      await tester.tap(find.text('A'));
      await tester.pump();
      await tester.tap(next);
      await tester.pumpAndSettle();

      expect(find.text('Finish'), findsOneWidget);
      await tester.tap(next); // Slider untouched.
      await tester.pump(); // The submit runs; the spinner then stays up.
      await tester.pump();

      expect(sent, {
        'plan': 'pro',
        'topics': ['a'],
        'level': 5,
      });
      expect(completed, 1);
    },
  );

  testWidgets('onExit shows the back arrow on step 1 and is called', (
    tester,
  ) async {
    var exits = 0;
    await pump(
      tester,
      quiz: documentOf([
        {'type': 'info', 'title': 'First'},
        {'type': 'info', 'title': 'Second'},
      ]),
      onSubmit: (_) async => const QuizAccepted(complete: true),
      onExit: () => exits++,
    );
    expect(find.byKey(const ValueKey('quiz-back')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quiz-back')));
    await tester.pump();
    expect(exits, 1);
    expect(find.text('First'), findsOneWidget);

    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quiz-back')));
    await tester.pumpAndSettle();
    expect(exits, 1);
    expect(find.text('First'), findsOneWidget);
  });

  testWidgets('onExit hides the back arrow on step 1 while submitting', (
    tester,
  ) async {
    final pending = Completer<QuizSubmitResult>();
    var exits = 0;
    await pump(
      tester,
      quiz: documentOf([
        {'type': 'info', 'title': 'Only'},
      ]),
      onSubmit: (_) => pending.future,
      onExit: () => exits++,
    );
    expect(find.byKey(const ValueKey('quiz-back')), findsOneWidget);

    await tester.tap(next);
    await tester.pump();
    expect(find.byKey(const ValueKey('quiz-back')), findsNothing);

    pending.complete(const QuizSubmitUnavailable());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quiz-back')), findsOneWidget);
    expect(exits, 0);
  });

  testWidgets(
    'after a failed submit, back returns to answering and only then exits',
    (tester) async {
      var exits = 0;
      await pump(
        tester,
        quiz: singleQuestion(),
        onSubmit: (_) async => const QuizSubmitUnavailable(),
        onExit: () => exits++,
      );

      await tester.tap(find.text('Free'));
      await tester.pump();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('quiz-retry')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('quiz-back')));
      await tester.pumpAndSettle();
      expect(exits, 0);
      expect(find.byKey(const ValueKey('quiz-retry')), findsNothing);
      expect(find.byKey(const ValueKey('quiz-next')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('quiz-back')));
      await tester.pumpAndSettle();
      expect(exits, 1);
    },
  );

  testWidgets('without onExit step 1 has no back arrow', (tester) async {
    await pump(
      tester,
      quiz: documentOf([
        {'type': 'info', 'title': 'First'},
      ]),
      onSubmit: (_) async => const QuizAccepted(complete: true),
    );
    expect(find.byKey(const ValueKey('quiz-back')), findsNothing);
  });

  testWidgets('back returns to the previous step and keeps the answer', (
    tester,
  ) async {
    await pump(
      tester,
      quiz: documentOf([
        {
          'type': 'single',
          'fieldKey': 'plan',
          'title': 'Plan?',
          'options': [
            {'key': 'free', 'label': 'Free'},
          ],
        },
        {'type': 'info', 'title': 'Second'},
      ]),
      onSubmit: (_) async => const QuizAccepted(complete: true),
    );

    expect(find.byKey(const ValueKey('quiz-back')), findsNothing);

    await tester.tap(find.text('Free'));
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('quiz-back')));
    await tester.pumpAndSettle();
    expect(find.text('Plan?'), findsOneWidget);
    expect(
      tester
          .widget<ListTile>(
            find.ancestor(
              of: find.text('Free'),
              matching: find.byType(ListTile),
            ),
          )
          .selected,
      isTrue,
    );
  });

  testWidgets(
    'a failed submit shows retry, back and skip, and nothing completes',
    (tester) async {
      var completed = 0;
      var skipped = 0;
      var attempts = 0;
      await pump(
        tester,
        quiz: singleQuestion(),
        onSubmit: (_) async {
          attempts++;
          return attempts == 1
              ? const QuizSubmitUnavailable()
              : const QuizAccepted(complete: true);
        },
        onCompleted: () => completed++,
        onSkip: () => skipped++,
      );

      await tester.tap(find.text('Free'));
      await tester.pump();
      await tester.tap(next);
      await tester.pumpAndSettle();

      expect(completed, 0);
      expect(find.text('Could not send your answers.'), findsOneWidget);
      expect(find.byKey(const ValueKey('quiz-back')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('quiz-skip')));
      expect(skipped, 1);

      await tester.tap(find.byKey(const ValueKey('quiz-retry')));
      await tester.pump(); // The retry runs; the spinner then stays up.
      await tester.pump();
      expect(completed, 1);
    },
  );

  testWidgets('a version mismatch reports the quiz as outdated', (
    tester,
  ) async {
    var outdated = 0;
    await pump(
      tester,
      quiz: singleQuestion(),
      onSubmit: (_) async => const QuizVersionMismatch(publishedVersion: 4),
      onQuizOutdated: () => outdated++,
    );

    await tester.tap(find.text('Free'));
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();

    expect(outdated, 1);
  });

  testWidgets('the slider stores a touched value', (tester) async {
    Map<String, Object?>? sent;
    await pump(
      tester,
      quiz: documentOf([
        {
          'type': 'slider',
          'fieldKey': 'level',
          'title': 'Level?',
          'slider': {'min': 0, 'max': 10, 'step': 5},
        },
      ]),
      onSubmit: (answers) async {
        sent = answers;
        return const QuizAccepted(complete: true);
      },
    );

    expect(find.text('5'), findsOneWidget); // The midpoint shows.

    final slider = find.byType(Slider);
    await tester.drag(slider, const Offset(300, 0));
    await tester.pump();
    await tester.tap(next);
    await tester.pump(); // The submit runs; the spinner then stays up.
    await tester.pump();

    expect(sent?['level'], 10);
  });

  testWidgets('the progress counter advances', (tester) async {
    await pump(
      tester,
      quiz: documentOf([
        {'type': 'info', 'title': 'One'},
        {'type': 'info', 'title': 'Two'},
      ]),
      onSubmit: (_) async => const QuizAccepted(complete: true),
    );

    expect(find.text('1 / 2'), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
  });
}
