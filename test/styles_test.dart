import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_builder_flutter/quiz_builder_flutter.dart';

import 'support/documents.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    QuizBuilderTheme? theme,
    bool multi = false,
    List<String> selected = const [],
    bool header = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: [?theme]),
        home: Scaffold(
          body: header
              ? QuizProgressHeader(
                  index: 1,
                  total: 4,
                  canGoBack: true,
                  onBack: () {},
                  counterText: '2 / 4',
                )
              : QuizChoiceOptions(
                  options: const [
                    QuizOption(key: 'a', label: 'Alpha'),
                    QuizOption(key: 'b', label: 'Beta'),
                  ],
                  selected: selected,
                  multi: multi,
                  onChanged: (_) {},
                ),
        ),
      ),
    );
  }

  Future<BuildContext> contextOf(WidgetTester tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    return context;
  }

  final tile = find.byKey(const ValueKey('quiz-option-a'));
  ListTile listTile(WidgetTester t) => t.widget<ListTile>(
    find.descendant(of: tile, matching: find.byType(ListTile)),
  );
  Card card(WidgetTester t) =>
      t.widget<Card>(find.descendant(of: tile, matching: find.byType(Card)));

  group('option style', () {
    testWidgets('defaults keep the Material icons and the card shape', (
      tester,
    ) async {
      await pump(tester, multi: true, selected: ['a']);
      expect(find.byIcon(Icons.check_box), findsOneWidget);
      expect(find.byIcon(Icons.check_box_outline_blank), findsOneWidget);
      expect(listTile(tester).trailing, isNull);
      expect(listTile(tester).contentPadding, isNull);
      expect(card(tester).shape, isNull);
      expect(find.byKey(const ValueKey('quiz-option-mark')), findsNothing);
    });

    testWidgets('single choice defaults to the radio icons', (tester) async {
      await pump(tester, selected: ['a']);
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_off), findsOneWidget);
    });

    testWidgets('the rounded-square mark applies size, radius and colors', (
      tester,
    ) async {
      await pump(
        tester,
        selected: ['a'],
        theme: const QuizBuilderTheme(
          optionStyle: QuizOptionStyle(
            selectionMark: QuizSelectionMark.roundedSquare,
            markSize: 30,
            markRadius: 10,
            markColor: Colors.green,
            markCheckColor: Colors.yellow,
            markBorderColor: Colors.red,
          ),
        ),
      );
      final marks = find.byKey(const ValueKey('quiz-option-mark'));
      expect(marks, findsNWidgets(2));
      final selected = tester.widget<Container>(marks.first);
      final decoration = selected.decoration! as BoxDecoration;
      expect(decoration.color, Colors.green);
      expect(decoration.borderRadius, BorderRadius.circular(10));
      expect(tester.getSize(marks.first), const Size(30, 30));
      expect(
        tester.widget<Icon>(find.byIcon(Icons.check)).color,
        Colors.yellow,
      );
      final unselected = tester.widget<Container>(marks.last);
      final border = (unselected.decoration! as BoxDecoration).border!;
      expect((border as Border).top.color, Colors.red);
      expect(
        (unselected.decoration! as BoxDecoration).color,
        Colors.transparent,
      );
    });

    testWidgets('a leading builder moves the mark to the trailing side', (
      tester,
    ) async {
      await pump(
        tester,
        theme: QuizBuilderTheme(
          optionStyle: QuizOptionStyle(
            leadingBuilder: (context, option, selected) => option.key == 'a'
                ? const Icon(Icons.star, key: ValueKey('star'))
                : null,
          ),
        ),
      );
      expect(find.byKey(const ValueKey('star')), findsOneWidget);
      expect(listTile(tester).trailing, isNotNull);
      // The option without a custom leading keeps the default placement.
      final other = find.descendant(
        of: find.byKey(const ValueKey('quiz-option-b')),
        matching: find.byType(ListTile),
      );
      expect(tester.widget<ListTile>(other).trailing, isNull);
      expect(tester.widget<ListTile>(other).leading, isNotNull);
    });

    testWidgets('an explicit leading mark sits next to the custom leading', (
      tester,
    ) async {
      await pump(
        tester,
        theme: QuizBuilderTheme(
          optionStyle: QuizOptionStyle(
            markPosition: QuizMarkPosition.leading,
            leadingBuilder: (_, _, _) => const Icon(Icons.star),
          ),
        ),
      );
      expect(find.byIcon(Icons.star), findsNWidgets(2));
      expect(listTile(tester).trailing, isNull);
    });

    testWidgets('padding, radius and borders apply to the tile', (
      tester,
    ) async {
      await pump(
        tester,
        selected: ['b'],
        theme: const QuizBuilderTheme(
          optionStyle: QuizOptionStyle(
            padding: EdgeInsets.all(20),
            borderRadius: BorderRadius.all(Radius.circular(20)),
            borderColor: Colors.grey,
            selectedBorderColor: Colors.blue,
            borderWidth: 3,
          ),
        ),
      );
      expect(listTile(tester).contentPadding, const EdgeInsets.all(20));
      final unselected = card(tester).shape! as RoundedRectangleBorder;
      expect(unselected.borderRadius, BorderRadius.circular(20));
      expect(unselected.side, const BorderSide(color: Colors.grey, width: 3));
      final other = tester.widget<Card>(
        find.descendant(
          of: find.byKey(const ValueKey('quiz-option-b')),
          matching: find.byType(Card),
        ),
      );
      expect((other.shape! as RoundedRectangleBorder).side.color, Colors.blue);
    });

    testWidgets('a translucent border is painted by the card only', (
      tester,
    ) async {
      await pump(
        tester,
        theme: const QuizBuilderTheme(
          optionStyle: QuizOptionStyle(
            borderColor: Colors.black12,
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
      );
      final cardShape = card(tester).shape! as RoundedRectangleBorder;
      final tileShape = listTile(tester).shape! as RoundedRectangleBorder;
      expect(cardShape.side.color, Colors.black12);
      expect(tileShape.side, BorderSide.none);
      expect(tileShape.borderRadius, cardShape.borderRadius);
    });

    test('copyWith keeps what is not replaced', () {
      const style = QuizOptionStyle(markSize: 30);
      final copy = style.copyWith(markRadius: 3);
      expect(copy.markSize, 30);
      expect(copy.markRadius, 3);
      expect(copy.selectionMark, QuizSelectionMark.material);
    });
  });

  group('progress style', () {
    testWidgets('defaults keep the 4 px bar and the arrow button', (
      tester,
    ) async {
      await pump(tester, header: true);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byKey(const ValueKey('quiz-progress')),
      );
      expect(bar.minHeight, 4);
      expect(bar.borderRadius, BorderRadius.circular(4));
      expect(bar.backgroundColor, isNotNull);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.text('2 / 4'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('quiz-progress'))).height,
        4,
      );
    });

    testWidgets('bar height, radius and track color apply', (tester) async {
      await pump(
        tester,
        header: true,
        theme: const QuizBuilderTheme(
          progressColor: Colors.orange,
          progressStyle: QuizProgressStyle(
            barHeight: 10,
            barRadius: 2,
            trackColor: Colors.black12,
          ),
        ),
      );
      final bar = tester.widget<LinearProgressIndicator>(
        find.byKey(const ValueKey('quiz-progress')),
      );
      expect(bar.minHeight, 10);
      expect(bar.borderRadius, BorderRadius.circular(2));
      expect(bar.backgroundColor, Colors.black12);
      expect(bar.color, Colors.orange);
    });

    testWidgets('theme slots style the track and the counter', (tester) async {
      await pump(
        tester,
        header: true,
        theme: const QuizBuilderTheme(
          progressTrackColor: Colors.grey,
          progressBarHeight: 7,
          stepCounterStyle: TextStyle(fontSize: 11),
        ),
      );
      final bar = tester.widget<LinearProgressIndicator>(
        find.byKey(const ValueKey('quiz-progress')),
      );
      expect(bar.minHeight, 7);
      expect(bar.backgroundColor, Colors.grey);
      expect(tester.widget<Text>(find.text('2 / 4')).style?.fontSize, 11);
    });

    testWidgets('progressStyle still wins over the theme slots', (
      tester,
    ) async {
      await pump(
        tester,
        header: true,
        theme: const QuizBuilderTheme(
          progressTrackColor: Colors.grey,
          progressBarHeight: 7,
          stepCounterStyle: TextStyle(fontSize: 11),
          progressStyle: QuizProgressStyle(
            barHeight: 10,
            trackColor: Colors.black12,
            counterStyle: TextStyle(fontSize: 20),
          ),
        ),
      );
      final bar = tester.widget<LinearProgressIndicator>(
        find.byKey(const ValueKey('quiz-progress')),
      );
      expect(bar.minHeight, 10);
      expect(bar.backgroundColor, Colors.black12);
      expect(tester.widget<Text>(find.text('2 / 4')).style?.fontSize, 20);
    });

    testWidgets('the back builder replaces the arrow and calls onBack', (
      tester,
    ) async {
      var backs = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: [
              QuizBuilderTheme(
                progressStyle: QuizProgressStyle(
                  backBuilder: (context, onBack, tooltip) => GestureDetector(
                    key: const ValueKey('custom-back'),
                    onTap: onBack,
                    child: Text(tooltip),
                  ),
                ),
              ),
            ],
          ),
          home: Scaffold(
            body: QuizProgressHeader(
              index: 1,
              total: 4,
              canGoBack: true,
              onBack: () => backs++,
              counterText: '2 / 4',
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.arrow_back), findsNothing);
      expect(find.text('Back'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('custom-back')));
      expect(backs, 1);
    });

    testWidgets('counter format, style and side width apply', (tester) async {
      await pump(
        tester,
        header: true,
        theme: QuizBuilderTheme(
          progressStyle: QuizProgressStyle(
            counterFormat: (current, total) => '$current of $total',
            counterStyle: const TextStyle(fontSize: 9),
            sideWidth: 64,
          ),
        ),
      );
      expect(find.text('2 of 4'), findsOneWidget);
      expect(tester.widget<Text>(find.text('2 of 4')).style?.fontSize, 9);
      expect(
        tester
            .getSize(
              find
                  .ancestor(
                    of: find.text('2 of 4'),
                    matching: find.byType(SizedBox),
                  )
                  .first,
            )
            .width,
        64,
      );
    });

    test('copyWith keeps what is not replaced', () {
      const style = QuizProgressStyle(barHeight: 8);
      final copy = style.copyWith(barRadius: 1);
      expect(copy.barHeight, 8);
      expect(copy.barRadius, 1);
    });
  });

  group('theme extension', () {
    testWidgets(
      'the new fields default to null and survive copyWith and lerp',
      (tester) async {
        final context = await contextOf(tester);
        const base = QuizBuilderTheme();
        expect(base.optionStyle, isNull);
        expect(base.progressStyle, isNull);
        expect(
          base.resolveOptionStyle(context).selectionMark,
          QuizSelectionMark.material,
        );
        const style = QuizOptionStyle(markSize: 20);
        const progress = QuizProgressStyle(barHeight: 6);
        final copy = base.copyWith(optionStyle: style, progressStyle: progress);
        expect(copy.optionStyle, same(style));
        expect(copy.progressStyle, same(progress));
        expect(base.lerp(copy, 1).optionStyle, same(style));
        expect(copy.lerp(base, 1).progressStyle, isNull);
        expect(copy.lerp(base, 0).optionStyle, same(style));
        expect(copy.lerp(base, 0.49).progressStyle, same(progress));
        expect(base.lerp(copy, 0.5).optionStyle, same(style));
        expect(copy.lerp(null, 1), same(copy));
      },
    );

    test('the style classes compare by value', () {
      expect(
        const QuizOptionStyle(markSize: 2),
        const QuizOptionStyle(markSize: 2),
      );
      expect(
        const QuizOptionStyle(markSize: 2).hashCode,
        const QuizOptionStyle(markSize: 2).hashCode,
      );
      expect(
        const QuizOptionStyle(markSize: 2),
        isNot(const QuizOptionStyle(markSize: 3)),
      );
      expect(
        const QuizProgressStyle(barHeight: 2),
        const QuizProgressStyle(barHeight: 2),
      );
      expect(
        const QuizProgressStyle(barHeight: 2).hashCode,
        const QuizProgressStyle(barHeight: 2).hashCode,
      );
      expect(
        const QuizProgressStyle(barHeight: 2),
        isNot(const QuizProgressStyle(barHeight: 3)),
      );
    });

    testWidgets(
      'the shape falls back to the border color, then the default radius',
      (tester) async {
        final context = await contextOf(tester);
        const only = QuizBuilderTheme(
          optionStyle: QuizOptionStyle(
            borderColor: Colors.grey,
            selectedBorderColor: Colors.blue,
          ),
        );
        final plain =
            only.resolveOptionShape(context, selected: false)!
                as RoundedRectangleBorder;
        expect(plain.borderRadius, BorderRadius.circular(12));
        expect(plain.side.color, Colors.grey);
        final chosen =
            only.resolveOptionShape(context, selected: true)!
                as RoundedRectangleBorder;
        expect(chosen.side.color, Colors.blue);
        const sel = QuizBuilderTheme(
          optionStyle: QuizOptionStyle(borderColor: Colors.grey),
        );
        expect(
          (sel.resolveOptionShape(context, selected: true)!
                  as RoundedRectangleBorder)
              .side
              .color,
          Colors.grey,
        );
        expect(
          const QuizBuilderTheme().resolveOptionShape(context, selected: true),
          isNull,
        );
      },
    );
  });

  testWidgets('QuizFlow shows the styled mark and counter end to end', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: [
            QuizBuilderTheme(
              optionStyle: const QuizOptionStyle(
                selectionMark: QuizSelectionMark.roundedSquare,
              ),
              progressStyle: QuizProgressStyle(
                counterFormat: (c, t) => 'Step $c/$t',
              ),
            ),
          ],
        ),
        home: Scaffold(
          body: QuizFlow(
            quiz: documentOf([
              {
                'type': 'single',
                'fieldKey': 'plan',
                'title': 'Plan?',
                'options': [
                  {'key': 'free', 'label': 'Free'},
                ],
              },
            ]),
            onSubmit: (_) async => const QuizAccepted(complete: true),
            onCompleted: () {},
          ),
        ),
      ),
    );
    expect(find.text('Step 1/1'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz-option-mark')), findsOneWidget);
  });
}
