/// The published quiz document of AdminKit.Quiz and its parser.
///
/// The document is the snapshot a host serves from
/// `GET {prefix}/{quizKey}` (`MapQuizEndpoints` of the `AdminKit.Quiz`
/// NuGet package), schema version 1.
library;

/// The latest snapshot schema version this package reads.
const int quizSchemaVersion = 1;

/// A published quiz: ordered steps, served under one [quizKey] with a
/// [version] that changes on every publish.
class QuizDocument {
  /// Creates a document; most hosts get one from [QuizDocument.parse].
  const QuizDocument({
    required this.quizKey,
    required this.title,
    required this.version,
    required this.steps,
  });

  /// Parses the JSON document of `GET {prefix}/{quizKey}`.
  ///
  /// Throws a [FormatException] on an unknown `schemaVersion` or a shape
  /// this package does not know, so a caller can fail cleanly instead of
  /// rendering half a quiz.
  factory QuizDocument.parse(Object? json) {
    final doc = _map(json, 'quiz');
    final schema = doc['schemaVersion'];
    if (schema != quizSchemaVersion) {
      throw FormatException('Unsupported quiz schemaVersion: $schema');
    }
    final steps = doc['steps'];
    if (steps is! List) {
      throw const FormatException('quiz.steps is not a list');
    }
    return QuizDocument(
      quizKey: _string(doc, 'quizKey'),
      title: _string(doc, 'title'),
      version: _int(doc, 'version'),
      steps: List.unmodifiable([
        for (final s in steps) _parseStep(_map(s, 'step')),
      ]),
    );
  }

  /// The stable key the quiz is served under.
  final String quizKey;

  /// The admin-facing title of the quiz.
  final String title;

  /// The published version; send it back with the answers.
  final int version;

  /// The steps in display order.
  final List<QuizStep> steps;

  /// The steps that take an answer, in display order.
  Iterable<QuizStep> get questions => steps.where((s) => s.isQuestion);
}

/// One option of a choice step.
class QuizOption {
  /// Creates an option.
  const QuizOption({
    required this.key,
    required this.label,
    this.exclusive = false,
  });

  /// The stable key stored as the answer value.
  final String key;

  /// The text shown to the user.
  final String label;

  /// In a multiple-choice step, selecting this option clears every other
  /// selection, and selecting any other option clears this one. Defaults to
  /// `false`; ignored by single-choice steps.
  final bool exclusive;
}

/// One screen of the quiz. Only a question step has a [fieldKey].
sealed class QuizStep {
  const QuizStep({
    required this.title,
    this.text,
    this.backgroundImageUrl,
    this.fieldKey,
  });

  /// The heading of the step.
  final String title;

  /// Optional supporting text under the title.
  final String? text;

  /// Optional background image for the whole step.
  final String? backgroundImageUrl;

  /// The answers-document key of a question step; `null` on an info step.
  final String? fieldKey;

  /// True when the step takes an answer.
  bool get isQuestion => fieldKey != null;
}

/// A step with no question: title and text only.
final class InfoStep extends QuizStep {
  /// Creates an info step.
  const InfoStep({required super.title, super.text, super.backgroundImageUrl});
}

/// A question with exactly one answer out of [options].
final class SingleChoiceStep extends QuizStep {
  /// Creates a single-choice step.
  const SingleChoiceStep({
    required super.title,
    required String super.fieldKey,
    required this.options,
    super.text,
    super.backgroundImageUrl,
  });

  /// The options, in display order.
  final List<QuizOption> options;
}

/// A question with one or more answers out of [options].
final class MultiChoiceStep extends QuizStep {
  /// Creates a multiple-choice step.
  const MultiChoiceStep({
    required super.title,
    required String super.fieldKey,
    required this.options,
    super.text,
    super.backgroundImageUrl,
  });

  /// The options, in display order.
  final List<QuizOption> options;
}

/// A question answered with a whole number on a stepped range.
final class SliderStep extends QuizStep {
  /// Creates a slider step.
  const SliderStep({
    required super.title,
    required String super.fieldKey,
    required this.min,
    required this.max,
    required this.step,
    this.minLabel,
    this.maxLabel,
    super.text,
    super.backgroundImageUrl,
  });

  /// The lowest value.
  final int min;

  /// The highest value.
  final int max;

  /// The distance between two values; the answer sits on this grid.
  final int step;

  /// Optional label under [min].
  final String? minLabel;

  /// Optional label under [max].
  final String? maxLabel;

  /// Where an untouched slider sits: the middle of the range, on the grid.
  int get defaultValue => min + ((max - min) ~/ step ~/ 2) * step;

  /// The number of positions on the grid after [min].
  int get divisions => (max - min) ~/ step;
}

QuizStep _parseStep(Map<String, Object?> step) {
  final title = _string(step, 'title');
  final text = _optString(step, 'text');
  final image = _optString(step, 'backgroundImageUrl');
  switch (_string(step, 'type')) {
    case 'info':
      return InfoStep(title: title, text: text, backgroundImageUrl: image);
    case 'single':
      return SingleChoiceStep(
        title: title,
        text: text,
        backgroundImageUrl: image,
        fieldKey: _string(step, 'fieldKey'),
        options: _options(step),
      );
    case 'multi':
      return MultiChoiceStep(
        title: title,
        text: text,
        backgroundImageUrl: image,
        fieldKey: _string(step, 'fieldKey'),
        options: _options(step),
      );
    case 'slider':
      final slider = _map(step['slider'], 'slider');
      final min = _int(slider, 'min');
      final max = _int(slider, 'max');
      final stride = _int(slider, 'step');
      if (stride <= 0 || max <= min) {
        throw const FormatException('slider range is invalid');
      }
      return SliderStep(
        title: title,
        text: text,
        backgroundImageUrl: image,
        fieldKey: _string(step, 'fieldKey'),
        min: min,
        max: max,
        step: stride,
        minLabel: _optString(slider, 'minLabel'),
        maxLabel: _optString(slider, 'maxLabel'),
      );
    default:
      throw FormatException('Unknown step type: ${step['type']}');
  }
}

List<QuizOption> _options(Map<String, Object?> step) {
  final raw = step['options'];
  if (raw is! List || raw.isEmpty) {
    throw const FormatException('step.options is missing');
  }
  return List.unmodifiable([
    for (final o in raw)
      QuizOption(
        key: _string(_map(o, 'option'), 'key'),
        label: _string(_map(o, 'option'), 'label'),
        exclusive: _map(o, 'option')['exclusive'] == true,
      ),
  ]);
}

Map<String, Object?> _map(Object? value, String what) {
  if (value is Map<String, Object?>) return value;
  throw FormatException('$what is not an object');
}

String _string(Map<String, Object?> map, String key) {
  final value = map[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('$key is missing');
}

String? _optString(Map<String, Object?> map, String key) {
  final value = map[key];
  return value is String && value.isNotEmpty ? value : null;
}

int _int(Map<String, Object?> map, String key) {
  final value = map[key];
  if (value is int) return value;
  throw FormatException('$key is not an integer');
}
