/// The whole quiz from a URL: fetch, render, submit.
library;

// The package stays on the flutter/material compatibility layer on purpose:
// its public API (ThemeExtension, ThemeData, ButtonStyle) must match the types
// of host apps that have not migrated to material_ui yet. The import is
// deprecated upstream; the 0.2.0 release migrates together with the ecosystem.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../client.dart';
import '../model.dart';
import '../strings.dart';
import '../theme.dart';
import 'quiz_flow.dart';

/// Fetches the published quiz [quizKey] from the endpoints under a URL,
/// renders it with [QuizFlow] and submits the answers.
///
/// It also handles the edges: a loading indicator, a retry screen when the
/// server is unreachable, [onNotPublished] when nothing is published (hide
/// the quiz and move on), and a refetch when the quiz was republished while
/// the user answered (the new version starts over with a notice).
///
/// [onCompleted] fires once after the answers were accepted; persist your
/// "done" flag there and nowhere else, so a skipped or failed quiz shows
/// again on the next launch.
class QuizView extends StatefulWidget {
  /// Creates the view over an existing [client].
  const QuizView({
    super.key,
    required this.client,
    required this.quizKey,
    required this.clientId,
    required this.onCompleted,
    this.onNotPublished,
    this.onSkip,
    this.complete = true,
    this.strings = const QuizBuilderStrings(),
  });

  /// Creates the view and its client from the [endpoint] URL the host mapped
  /// the quiz endpoints under (for example
  /// `Uri.parse('https://api.example.com/quiz')`).
  QuizView.endpoint({
    Key? key,
    required Uri endpoint,
    http.Client? httpClient,
    Map<String, String> headers = const {},
    required String quizKey,
    required String clientId,
    required VoidCallback onCompleted,
    VoidCallback? onNotPublished,
    VoidCallback? onSkip,
    bool complete = true,
    QuizBuilderStrings strings = const QuizBuilderStrings(),
  }) : this(
         key: key,
         client: QuizClient(
           endpoint: endpoint,
           httpClient: httpClient,
           headers: headers,
         ),
         quizKey: quizKey,
         clientId: clientId,
         onCompleted: onCompleted,
         onNotPublished: onNotPublished,
         onSkip: onSkip,
         complete: complete,
         strings: strings,
       );

  /// The client for the quiz endpoints.
  final QuizClient client;

  /// The key of the quiz to show.
  final String quizKey;

  /// The anonymous client id; make it once with [QuizClientId.generate],
  /// store it on the device and pass the same value every time.
  final String clientId;

  /// Called once after the answers were accepted.
  final VoidCallback onCompleted;

  /// Called when the quiz does not exist or is not published; without it the
  /// not-published case shows the retry screen.
  final VoidCallback? onNotPublished;

  /// Called when the user leaves a failed submit without the answers being
  /// sent; without it the skip button does not show.
  final VoidCallback? onSkip;

  /// Sent with the answers: `true` marks the send as the last one, so the
  /// server requires every question answered.
  final bool complete;

  /// The texts of the buttons and messages.
  final QuizBuilderStrings strings;

  @override
  State<QuizView> createState() => _QuizViewState();
}

enum _LoadPhase { loading, failed, ready }

class _QuizViewState extends State<QuizView> {
  _LoadPhase _phase = _LoadPhase.loading;
  QuizDocument? _quiz;
  bool _showChangedNotice = false;
  int _flowGeneration = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool quizChanged = false}) async {
    setState(() {
      _phase = _LoadPhase.loading;
      _showChangedNotice = quizChanged;
    });
    final result = await widget.client.fetch(widget.quizKey);
    if (!mounted) return;
    switch (result) {
      case QuizFetched(:final quiz):
        setState(() {
          _quiz = quiz;
          _flowGeneration++;
          _phase = _LoadPhase.ready;
        });
      case QuizNotPublished():
        if (widget.onNotPublished case final onNotPublished?) {
          onNotPublished();
        } else {
          setState(() => _phase = _LoadPhase.failed);
        }
      case QuizFetchInvalid() || QuizFetchUnavailable():
        setState(() => _phase = _LoadPhase.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = QuizBuilderTheme.of(context);
    switch (_phase) {
      case _LoadPhase.loading:
        return const Center(
          child: CircularProgressIndicator(key: ValueKey('quiz-loading')),
        );
      case _LoadPhase.failed:
        return Center(
          child: Padding(
            padding: theme.resolveStepPadding(context),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.strings.loadFailed,
                  style: theme.resolveTextStyle(context, onImage: false),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const ValueKey('quiz-load-retry'),
                  style: theme.primaryButtonStyle,
                  onPressed: () => _load(),
                  child: Text(widget.strings.retry),
                ),
                if (widget.onSkip case final onSkip?)
                  TextButton(
                    key: const ValueKey('quiz-load-skip'),
                    style: theme.secondaryButtonStyle,
                    onPressed: onSkip,
                    child: Text(widget.strings.skip),
                  ),
              ],
            ),
          ),
        );
      case _LoadPhase.ready:
        final quiz = _quiz!;
        return Column(
          children: [
            if (_showChangedNotice)
              MaterialBanner(
                key: const ValueKey('quiz-changed'),
                content: Text(widget.strings.changed),
                actions: [
                  TextButton(
                    onPressed: () => setState(() => _showChangedNotice = false),
                    child: const Text('OK'),
                  ),
                ],
              ),
            Expanded(
              child: QuizFlow(
                key: ValueKey('quiz-flow-$_flowGeneration'),
                quiz: quiz,
                strings: widget.strings,
                onSubmit: (answers) => widget.client.submit(
                  quizKey: widget.quizKey,
                  clientId: widget.clientId,
                  version: quiz.version,
                  answers: answers,
                  complete: widget.complete,
                ),
                onCompleted: widget.onCompleted,
                onSkip: widget.onSkip,
                onQuizOutdated: () => _load(quizChanged: true),
              ),
            ),
          ],
        );
    }
  }
}
