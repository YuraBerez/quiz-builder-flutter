import 'package:quiz_builder_flutter/quiz_builder_flutter.dart';

/// The snapshot JSON of a quiz with all four step types.
Map<String, Object?> fullDocumentJson({int version = 3}) => {
  'schemaVersion': 1,
  'quizKey': 'onboarding',
  'title': 'Onboarding',
  'version': version,
  'steps': [
    {
      'type': 'info',
      'title': 'Welcome',
      'text': 'A short intro.',
      'backgroundImageUrl': 'https://example.com/bg.png',
    },
    {
      'type': 'single',
      'fieldKey': 'plan',
      'title': 'Plan?',
      'options': [
        {'key': 'free', 'label': 'Free'},
        {'key': 'pro', 'label': 'Pro'},
      ],
    },
    {
      'type': 'multi',
      'fieldKey': 'topics',
      'title': 'Topics?',
      'options': [
        {'key': 'a', 'label': 'A'},
        {'key': 'b', 'label': 'B'},
      ],
    },
    {
      'type': 'slider',
      'fieldKey': 'level',
      'title': 'Level?',
      'slider': {
        'min': 0,
        'max': 10,
        'step': 5,
        'minLabel': 'Low',
        'maxLabel': 'High',
      },
    },
  ],
};

/// The parsed quiz of [fullDocumentJson].
QuizDocument fullDocument({int version = 3}) =>
    QuizDocument.parse(fullDocumentJson(version: version));

/// A quiz of the given [steps] only.
QuizDocument documentOf(List<Map<String, Object?>> steps) =>
    QuizDocument.parse({
      'schemaVersion': 1,
      'quizKey': 'q',
      'title': 'Q',
      'version': 1,
      'steps': steps,
    });
