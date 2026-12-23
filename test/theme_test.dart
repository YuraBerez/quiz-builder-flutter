import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_builder_flutter/quiz_builder_flutter.dart';

void main() {
  Future<BuildContext> contextOf(
    WidgetTester tester, {
    ThemeData? theme,
  }) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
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

  testWidgets('without the extension everything resolves from ThemeData', (
    tester,
  ) async {
    final theme = ThemeData(
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 40),
        bodyLarge: TextStyle(fontSize: 18),
      ),
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
    );
    final context = await contextOf(tester, theme: theme);
    final quizTheme = QuizBuilderTheme.of(context);

    expect(quizTheme.resolveTitleStyle(context, onImage: false).fontSize, 40);
    expect(quizTheme.resolveTextStyle(context, onImage: false).fontSize, 18);
    expect(quizTheme.resolveProgressColor(context), theme.colorScheme.primary);
    expect(quizTheme.resolveStepPadding(context), const EdgeInsets.all(24));
  });

  testWidgets('on an image the foreground defaults to white', (tester) async {
    final context = await contextOf(tester);
    final quizTheme = QuizBuilderTheme.of(context);
    expect(
      quizTheme.resolveTitleStyle(context, onImage: true).color,
      Colors.white,
    );
    expect(
      quizTheme.resolveImageScrim(context),
      Colors.black.withValues(alpha: 0.4),
    );
  });

  testWidgets('the registered extension wins over the defaults', (
    tester,
  ) async {
    const extension = QuizBuilderTheme(
      titleStyle: TextStyle(fontSize: 11),
      onImageColor: Colors.amber,
      imageScrim: Colors.black87,
      stepPadding: EdgeInsets.all(8),
      progressColor: Colors.pink,
    );
    final context = await contextOf(
      tester,
      theme: ThemeData(extensions: const [extension]),
    );
    final quizTheme = QuizBuilderTheme.of(context);

    expect(quizTheme.resolveTitleStyle(context, onImage: false).fontSize, 11);
    expect(
      quizTheme.resolveTitleStyle(context, onImage: true).color,
      Colors.amber,
    );
    expect(quizTheme.resolveImageScrim(context), Colors.black87);
    expect(quizTheme.resolveStepPadding(context), const EdgeInsets.all(8));
    expect(quizTheme.resolveProgressColor(context), Colors.pink);
  });

  test('copyWith keeps what is not replaced', () {
    const theme = QuizBuilderTheme(progressColor: Colors.pink);
    final copy = theme.copyWith(imageScrim: Colors.black12);
    expect(copy.progressColor, Colors.pink);
    expect(copy.imageScrim, Colors.black12);
  });

  test('lerp interpolates the colors', () {
    const a = QuizBuilderTheme(progressColor: Color(0xFF000000));
    const b = QuizBuilderTheme(progressColor: Color(0xFFFFFFFF));
    final mid = a.lerp(b, 0.5).progressColor!;
    expect(mid.r, closeTo(0.5, 0.01));
  });
}
