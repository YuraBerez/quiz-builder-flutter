import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_builder_flutter/quiz_builder_flutter.dart';

void main() {
  Future<List<List<String>>> tapSequence(
    WidgetTester tester,
    List<String> initial,
    String tapKey,
  ) async {
    final calls = <List<String>>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizChoiceOptions(
            options: const [
              QuizOption(key: 'a', label: 'Alpha'),
              QuizOption(key: 'b', label: 'Beta'),
              QuizOption(key: 'x', label: 'None', exclusive: true),
              QuizOption(key: 'y', label: 'Unsure', exclusive: true),
            ],
            selected: initial,
            multi: true,
            onChanged: calls.add,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(ValueKey('quiz-option-$tapKey')));
    return calls;
  }

  testWidgets('an exclusive option replaces the whole selection', (
    tester,
  ) async {
    final calls = await tapSequence(tester, ['a', 'b'], 'x');
    expect(calls.single, ['x']);
  });

  testWidgets('an exclusive option replaces another exclusive one', (
    tester,
  ) async {
    final calls = await tapSequence(tester, ['x'], 'y');
    expect(calls.single, ['y']);
  });

  testWidgets('a regular option removes every selected exclusive option', (
    tester,
  ) async {
    final calls = await tapSequence(tester, ['x', 'y'], 'a');
    expect(calls.single, ['a']);
  });

  testWidgets('regular options still accumulate', (tester) async {
    final calls = await tapSequence(tester, ['a'], 'b');
    expect(calls.single, ['a', 'b']);
  });

  testWidgets('tapping a selected exclusive option deselects it', (
    tester,
  ) async {
    final calls = await tapSequence(tester, ['x'], 'x');
    expect(calls.single, isEmpty);
  });
}
