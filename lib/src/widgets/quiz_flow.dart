/// The step-by-step quiz screen.
library;

// The package stays on the flutter/material compatibility layer on purpose:
// its public API (ThemeExtension, ThemeData, ButtonStyle) must match the types
// of host apps that have not migrated to material_ui yet. The import is
// deprecated upstream; the 0.2.0 release migrates together with the ecosystem.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../client.dart';
import '../model.dart';
import '../strings.dart';
import '../theme.dart';
import 'step_views.dart';

/// Renders a fetched [QuizDocument] step by step, collects the answers and
/// hands them to [onSubmit] after the last step.
///
/// The flow enforces the step rules: a choice question needs a selection
/// (a multiple choice at least one), an untouched slider answers with its
/// midpoint, an info step just continues. After a failed submit the user can
/// retry, go back or skip; nothing is marked done unless the submit was
/// accepted.
///
/// Styling comes from the ambient [ThemeData] and its [QuizBuilderTheme]
/// extension; the texts from [QuizBuilderStrings]. For a different layout,
/// compose the step view widgets yourself instead.
class QuizFlow extends StatefulWidget {
  /// Creates the flow for [quiz].
  const QuizFlow({
    super.key,
    required this.quiz,
    required this.onSubmit,
    required this.onCompleted,
    this.onSkip,
    this.onQuizOutdated,
    this.onExit,
    this.strings = const QuizBuilderStrings(),
  });

  /// The fetched quiz.
  final QuizDocument quiz;

  /// Sends the collected answers; usually `(a) => client.submit(...)`.
  ///
  /// The map holds, per question `fieldKey`: an option key (single choice),
  /// a list of option keys (multiple choice) or a whole number (slider).
  final Future<QuizSubmitResult> Function(Map<String, Object?> answers)
  onSubmit;

  /// Called once after the submit was accepted.
  final VoidCallback onCompleted;

  /// Called when the user leaves a failed submit without the answers being
  /// sent; without it the skip button does not show.
  final VoidCallback? onSkip;

  /// Called when the submit answered that the quiz changed or was
  /// unpublished ([QuizVersionMismatch], [QuizSubmitNotPublished]): fetch
  /// the quiz again. [QuizView] does this for you.
  final VoidCallback? onQuizOutdated;

  /// Called when the user taps the back arrow on the first step.
  ///
  /// When set, step 1 shows the same back arrow later steps use and calls
  /// this instead of navigating; the host decides what leaving means (for
  /// example popping the route). When null, step 1 has no back arrow. The
  /// flow does not intercept the system back gesture: wrap it in a
  /// `PopScope` if the host needs that.
  final VoidCallback? onExit;

  /// The texts of the buttons and messages.
  final QuizBuilderStrings strings;

  @override
  State<QuizFlow> createState() => _QuizFlowState();
}

enum _Phase { answering, submitting, submitFailed }

class _QuizFlowState extends State<QuizFlow> {
  int _index = 0;
  _Phase _phase = _Phase.answering;
  final Map<String, Object?> _answers = {};

  QuizStep get _step => widget.quiz.steps[_index];

  bool get _isLast => _index == widget.quiz.steps.length - 1;

  bool get _canContinue => switch (_step) {
    InfoStep() => true,
    SliderStep() => true,
    SingleChoiceStep(fieldKey: final key) => _answers[key] != null,
    MultiChoiceStep(fieldKey: final key) =>
      (_answers[key] as List<String>? ?? const []).isNotEmpty,
  };

  void _next() {
    final step = _step;
    // An untouched slider answers with its midpoint.
    if (step is SliderStep) {
      _answers[step.fieldKey!] ??= step.defaultValue;
    }
    if (_isLast) {
      _submit();
    } else {
      setState(() => _index++);
    }
  }

  void _back() {
    if (_index == 0 && _phase == _Phase.answering) {
      widget.onExit?.call();
      return;
    }
    setState(() {
      if (_phase == _Phase.submitFailed) {
        _phase = _Phase.answering;
      } else if (_index > 0) {
        _index--;
      }
    });
  }

  Future<void> _submit() async {
    setState(() => _phase = _Phase.submitting);
    final result = await widget.onSubmit(Map.unmodifiable(_answers));
    if (!mounted) return;
    switch (result) {
      case QuizAccepted():
        widget.onCompleted();
      case QuizVersionMismatch() || QuizSubmitNotPublished():
        widget.onQuizOutdated?.call();
        setState(() => _phase = _Phase.submitFailed);
      case QuizRejected() || QuizSubmitUnavailable():
        setState(() => _phase = _Phase.submitFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _step;
    final onImage = step.backgroundImageUrl != null;
    var theme = Theme.of(context);
    if (onImage) {
      // The content sits on the scrim, so apply the on-image foreground.
      final onImageColor =
          QuizBuilderTheme.of(context).onImageColor ?? Colors.white;
      theme = theme.copyWith(
        textTheme: theme.textTheme.apply(
          bodyColor: onImageColor,
          displayColor: onImageColor,
        ),
        iconTheme: theme.iconTheme.copyWith(color: onImageColor),
      );
    }
    final padding = QuizBuilderTheme.of(context).resolveStepPadding(context);
    return Theme(
      data: theme,
      child: QuizStepBackground(
        imageUrl: step.backgroundImageUrl,
        child: SafeArea(
          child: Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                QuizProgressHeader(
                  index: _index,
                  total: widget.quiz.steps.length,
                  // Step 1 shows the exit arrow only while nothing is in
                  // flight, the same way it has no arrow without onExit.
                  canGoBack:
                      _index > 0 ||
                      _phase == _Phase.submitFailed ||
                      (widget.onExit != null && _phase != _Phase.submitting),
                  onBack: _back,
                  counterText: widget.strings.stepOf(
                    _index + 1,
                    widget.quiz.steps.length,
                  ),
                  backTooltip: widget.strings.back,
                  onImage: onImage,
                ),
                const SizedBox(height: 24),
                QuizStepHeader(step: step, onImage: onImage),
                const SizedBox(height: 16),
                Expanded(child: _body(step)),
                _actions(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(QuizStep step) {
    return switch (step) {
      InfoStep() => const SizedBox.shrink(),
      SingleChoiceStep(fieldKey: final key!, options: final options) =>
        QuizChoiceOptions(
          options: options,
          selected: switch (_answers[key]) {
            final String single => [single],
            _ => const [],
          },
          multi: false,
          onChanged: (values) => setState(() => _answers[key] = values.single),
        ),
      MultiChoiceStep(fieldKey: final key!, options: final options) =>
        QuizChoiceOptions(
          options: options,
          selected: _answers[key] as List<String>? ?? const [],
          multi: true,
          onChanged: (values) => setState(() => _answers[key] = values),
        ),
      SliderStep(fieldKey: final key!) && final slider => Center(
        child: QuizSliderInput(
          step: slider,
          value: _answers[key] as int? ?? slider.defaultValue,
          onChanged: (value) => setState(() => _answers[key] = value),
          onImage: step.backgroundImageUrl != null,
        ),
      ),
    };
  }

  Widget _actions(BuildContext context) {
    final strings = widget.strings;
    final quizTheme = QuizBuilderTheme.of(context);
    switch (_phase) {
      case _Phase.submitFailed:
        return Column(
          children: [
            Text(
              strings.submitFailed,
              style: quizTheme.resolveTextStyle(
                context,
                onImage: _step.backgroundImageUrl != null,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const ValueKey('quiz-retry'),
              style: quizTheme.primaryButtonStyle,
              onPressed: _submit,
              child: Text(strings.retry),
            ),
            if (widget.onSkip case final onSkip?)
              TextButton(
                key: const ValueKey('quiz-skip'),
                style: quizTheme.secondaryButtonStyle,
                onPressed: onSkip,
                child: Text(strings.skip),
              ),
          ],
        );
      case _Phase.submitting:
        return const FilledButton(
          onPressed: null,
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      case _Phase.answering:
        return FilledButton(
          key: const ValueKey('quiz-next'),
          style: quizTheme.primaryButtonStyle,
          onPressed: _canContinue ? _next : null,
          child: Text(_isLast ? strings.finish : strings.next),
        );
    }
  }
}
