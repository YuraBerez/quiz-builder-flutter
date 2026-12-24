import 'package:flutter/material.dart';
import 'package:quiz_builder_flutter/quiz_builder_flutter.dart';

/// Runs [QuizFlow] over a hard-coded quiz, so the demo works without a server.
///
/// Against a live AdminKit.Quiz backend, replace the body with:
///
/// ```dart
/// QuizView.endpoint(
///   endpoint: Uri.parse('https://api.example.com/quiz'),
///   quizKey: 'onboarding',
///   clientId: await stableClientId(),
///   onCompleted: () => debugPrint('done'),
/// )
/// ```
void main() => runApp(const ExampleApp());

/// The demo app: one screen with the quiz.
class ExampleApp extends StatelessWidget {
  /// Creates the app.
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'quiz_builder_flutter demo',
    theme: ThemeData(
      colorSchemeSeed: Colors.teal,
      extensions: const [
        // Optional: restyle the quiz. Unset fields follow the app theme.
        QuizBuilderTheme(imageScrim: Colors.black45),
      ],
    ),
    home: const QuizScreen(),
  );
}

/// An alternative look, shown by the Custom style toggle of the demo: rounded-square
/// marks, option icons, a taller progress bar and a custom back button.
/// Everything is optional; without it the quiz keeps the default look.
QuizBuilderTheme get _styledTheme => QuizBuilderTheme(
  optionStyle: QuizOptionStyle(
    selectionMark: QuizSelectionMark.roundedSquare,
    markRadius: 8,
    borderRadius: const BorderRadius.all(Radius.circular(16)),
    borderColor: Colors.black12,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    leadingBuilder: (context, option, selected) => switch (option.key) {
      'friend' => const Icon(Icons.people),
      'search' => const Icon(Icons.search),
      _ => null,
    },
  ),
  progressStyle: QuizProgressStyle(
    barHeight: 8,
    barRadius: 8,
    sideWidth: 64,
    counterFormat: (current, total) => '$current of $total',
    backBuilder: (context, onBack, tooltip) =>
        TextButton(onPressed: onBack, child: Text(tooltip)),
  ),
);

/// Shows the quiz and a thank-you message once it was submitted.
class QuizScreen extends StatefulWidget {
  /// Creates the screen.
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _done = false;
  bool _styled = false;

  static const _quiz = QuizDocument(
    quizKey: 'demo',
    title: 'Demo quiz',
    version: 1,
    steps: [
      InfoStep(
        title: 'Welcome!',
        text: 'Three quick questions to tailor the demo.',
      ),
      SingleChoiceStep(
        title: 'How did you hear about us?',
        fieldKey: 'source',
        options: [
          QuizOption(key: 'friend', label: 'A friend'),
          QuizOption(key: 'search', label: 'Web search'),
          QuizOption(key: 'other', label: 'Somewhere else'),
        ],
      ),
      MultiChoiceStep(
        title: 'What are you interested in?',
        fieldKey: 'interests',
        options: [
          QuizOption(key: 'fitness', label: 'Fitness'),
          QuizOption(key: 'reading', label: 'Reading'),
          QuizOption(key: 'music', label: 'Music'),
        ],
      ),
      SliderStep(
        title: 'How many minutes a day can you spare?',
        fieldKey: 'minutes',
        min: 5,
        max: 60,
        step: 5,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: _done
          ? const Center(child: Text('Thanks! Answers submitted.'))
          : Theme(
              data: _styled
                  ? Theme.of(context).copyWith(extensions: [_styledTheme])
                  : Theme.of(context),
              child: QuizFlow(
                key: ValueKey(_styled),
                quiz: _quiz,
                onSubmit: (answers) async {
                  // A real app calls QuizClient.submit here.
                  debugPrint('answers: $answers');
                  return const QuizAccepted(complete: true);
                },
                onCompleted: () => setState(() => _done = true),
              ),
            ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => setState(() => _styled = !_styled),
      label: Text(_styled ? 'Default style' : 'Custom style'),
    ),
  );
}
