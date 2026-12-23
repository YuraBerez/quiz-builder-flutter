/// The texts the quiz widgets show; override them to localize.
library;

/// The texts of [QuizFlow] and [QuizView]. The defaults are English;
/// pass your own to localize or rephrase them.
class QuizBuilderStrings {
  /// Creates the texts; every parameter has an English default.
  const QuizBuilderStrings({
    this.next = 'Next',
    this.back = 'Back',
    this.finish = 'Finish',
    this.retry = 'Try again',
    this.skip = 'Skip for now',
    this.submitFailed = 'Could not send your answers.',
    this.loadFailed = 'Could not load the quiz.',
    this.changed = 'The quiz changed. Here is the new version.',
    this.stepOf = _stepOf,
  });

  /// The button to the next step.
  final String next;

  /// The button to the previous step.
  final String back;

  /// The button on the last step.
  final String finish;

  /// The button that retries a failed load or submit.
  final String retry;

  /// The button that leaves a failed submit without the answers being sent.
  final String skip;

  /// Shown when the submit failed.
  final String submitFailed;

  /// Shown when the quiz could not be loaded.
  final String loadFailed;

  /// Shown when the quiz was republished while the user answered.
  final String changed;

  /// The progress counter; the default makes `'2 / 7'`.
  final String Function(int step, int count) stepOf;

  static String _stepOf(int step, int count) => '$step / $count';
}
