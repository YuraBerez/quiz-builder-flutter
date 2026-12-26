import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_builder_flutter/quiz_builder_flutter.dart';

import 'support/documents.dart';

void main() {
  group('QuizDocument.parse', () {
    test('parses the exclusive flag and defaults it to false', () {
      final doc = fullDocumentJson();
      doc['steps'] = [
        {
          'type': 'multi',
          'fieldKey': 'topics',
          'title': 'Topics?',
          'options': [
            {'key': 'a', 'label': 'A'},
            {'key': 'b', 'label': 'B', 'exclusive': true},
          ],
        },
      ];

      final multi = QuizDocument.parse(doc).steps.single as MultiChoiceStep;

      expect(multi.options[0].exclusive, isFalse);
      expect(multi.options[1].exclusive, isTrue);
    });

    test('parses a document with all four step types', () {
      final quiz = fullDocument();

      expect(quiz.quizKey, 'onboarding');
      expect(quiz.title, 'Onboarding');
      expect(quiz.version, 3);
      expect(quiz.steps, hasLength(4));
      expect(quiz.questions, hasLength(3));

      final info = quiz.steps[0] as InfoStep;
      expect(info.title, 'Welcome');
      expect(info.text, 'A short intro.');
      expect(info.backgroundImageUrl, 'https://example.com/bg.png');
      expect(info.isQuestion, isFalse);

      final single = quiz.steps[1] as SingleChoiceStep;
      expect(single.fieldKey, 'plan');
      expect(single.options.map((o) => o.key), ['free', 'pro']);
      expect(single.options.first.label, 'Free');

      final multi = quiz.steps[2] as MultiChoiceStep;
      expect(multi.fieldKey, 'topics');
      expect(multi.options, hasLength(2));

      final slider = quiz.steps[3] as SliderStep;
      expect(slider.fieldKey, 'level');
      expect(slider.min, 0);
      expect(slider.max, 10);
      expect(slider.step, 5);
      expect(slider.minLabel, 'Low');
      expect(slider.maxLabel, 'High');
      expect(slider.divisions, 2);
    });

    test('an untouched slider defaults to the middle of the grid', () {
      expect(
        (documentOf([_slider(min: 0, max: 10, step: 5)]).steps.single
                as SliderStep)
            .defaultValue,
        5,
      );
      expect(
        (documentOf([_slider(min: 1, max: 9, step: 2)]).steps.single
                as SliderStep)
            .defaultValue,
        5,
      );
      expect(
        (documentOf([_slider(min: 0, max: 5, step: 5)]).steps.single
                as SliderStep)
            .defaultValue,
        0,
      );
    });

    test('rejects an unknown schemaVersion', () {
      final json = fullDocumentJson()..['schemaVersion'] = 2;
      expect(() => QuizDocument.parse(json), throwsFormatException);
    });

    test('rejects a document that is not an object', () {
      expect(() => QuizDocument.parse('nope'), throwsFormatException);
      expect(() => QuizDocument.parse(null), throwsFormatException);
    });

    test('rejects an unknown step type', () {
      expect(
        () => documentOf([
          {'type': 'video', 'title': 'T'},
        ]),
        throwsFormatException,
      );
    });

    test('rejects a question without options', () {
      expect(
        () => documentOf([
          {'type': 'single', 'fieldKey': 'k', 'title': 'T', 'options': []},
        ]),
        throwsFormatException,
      );
      expect(
        () => documentOf([
          {'type': 'multi', 'fieldKey': 'k', 'title': 'T'},
        ]),
        throwsFormatException,
      );
    });

    test('rejects a broken slider range', () {
      expect(
        () => documentOf([_slider(min: 5, max: 5, step: 1)]),
        throwsFormatException,
      );
      expect(
        () => documentOf([_slider(min: 0, max: 10, step: 0)]),
        throwsFormatException,
      );
    });

    test('rejects a missing title and a non-integer version', () {
      final noTitle = fullDocumentJson()..remove('title');
      expect(() => QuizDocument.parse(noTitle), throwsFormatException);
      final badVersion = fullDocumentJson()..['version'] = '3';
      expect(() => QuizDocument.parse(badVersion), throwsFormatException);
    });
  });

  group('QuizClientId', () {
    test('generates a version 4 GUID', () {
      final id = QuizClientId.generate();
      expect(
        id,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
    });

    test('generates different values', () {
      expect(QuizClientId.generate(), isNot(QuizClientId.generate()));
    });
  });
}

Map<String, Object?> _slider({
  required int min,
  required int max,
  required int step,
}) => {
  'type': 'slider',
  'fieldKey': 'level',
  'title': 'Level?',
  'slider': {'min': min, 'max': max, 'step': step},
};
