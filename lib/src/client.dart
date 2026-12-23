/// The HTTP client for the quiz endpoints of AdminKit.Quiz.
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'model.dart';

/// Talks to the endpoints `MapQuizEndpoints` maps in an AdminKit.Quiz host:
/// `GET {endpoint}/{quizKey}` and `POST {endpoint}/{quizKey}/answers`.
///
/// An unwelcome case is a result ([QuizFetchResult], [QuizSubmitResult]),
/// not an exception.
class QuizClient {
  /// Creates a client for the quiz endpoints under [endpoint]
  /// (for example `Uri.parse('https://api.example.com/quiz')`).
  ///
  /// [httpClient] is yours to close; without one, each call uses a
  /// one-shot connection. [headers] go on every request (authorization,
  /// API keys).
  QuizClient({
    required this.endpoint,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 10),
    this.headers = const {},
  }) : _http = httpClient;

  /// The URL the host mapped the quiz endpoints under, without the quiz key.
  final Uri endpoint;

  /// The limit on each request.
  final Duration timeout;

  /// Extra headers sent with every request.
  final Map<String, String> headers;

  final http.Client? _http;

  Uri _uri(String quizKey, [String suffix = '']) {
    final path = endpoint.path.replaceAll(RegExp(r'/+$'), '');
    return endpoint.replace(
      path: '$path/${Uri.encodeComponent(quizKey)}$suffix',
    );
  }

  Future<T> _send<T>(Future<T> Function(http.Client client) call) async {
    final client = _http ?? http.Client();
    try {
      return await call(client).timeout(timeout);
    } finally {
      if (_http == null) client.close();
    }
  }

  /// Fetches the published quiz [quizKey].
  Future<QuizFetchResult> fetch(String quizKey) async {
    final http.Response response;
    try {
      response = await _send((c) => c.get(_uri(quizKey), headers: headers));
    } on Exception {
      // Offline, timeout or DNS.
      return const QuizFetchUnavailable();
    }
    switch (response.statusCode) {
      case 200:
        try {
          return QuizFetched(
            QuizDocument.parse(jsonDecode(utf8.decode(response.bodyBytes))),
          );
        } on FormatException catch (e) {
          return QuizFetchInvalid(e.message);
        }
      case 404:
        return const QuizNotPublished();
      default:
        return const QuizFetchUnavailable();
    }
  }

  /// Sends the answers of one anonymous client.
  ///
  /// [clientId] is a GUID the client makes once and keeps
  /// ([QuizClientId.generate]); [version] is the one of the fetched
  /// document. [answers] maps the `fieldKey` of a question to an option key
  /// (single choice), a list of option keys (multiple choice) or a whole
  /// number (slider). With [complete] every question needs an answer;
  /// `complete: false` saves a part, and a later send replaces it.
  Future<QuizSubmitResult> submit({
    required String quizKey,
    required String clientId,
    required int version,
    required Map<String, Object?> answers,
    bool complete = true,
  }) async {
    final http.Response response;
    try {
      response = await _send(
        (c) => c.post(
          _uri(quizKey, '/answers'),
          headers: {...headers, 'Content-Type': 'application/json'},
          body: jsonEncode({
            'clientId': clientId,
            'version': version,
            'answers': answers,
            'complete': complete,
          }),
        ),
      );
    } on Exception {
      return const QuizSubmitUnavailable();
    }
    switch (response.statusCode) {
      case 200:
        return QuizAccepted(complete: complete);
      case 404:
        return const QuizSubmitNotPublished();
      case 409:
        return QuizVersionMismatch(
          publishedVersion: _bodyInt(response, 'publishedVersion'),
        );
      case 400:
        return QuizRejected(problems: _bodyProblems(response));
      default:
        return const QuizSubmitUnavailable();
    }
  }

  static int? _bodyInt(http.Response response, String key) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final value = body is Map<String, Object?> ? body[key] : null;
      return value is int ? value : null;
    } on FormatException {
      return null;
    }
  }

  static List<String> _bodyProblems(http.Response response) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      final problems = body is Map<String, Object?> ? body['problems'] : null;
      if (problems is List) {
        return List.unmodifiable(problems.whereType<String>());
      }
    } on FormatException {
      // Fall through.
    }
    return const [];
  }
}

/// The result of [QuizClient.fetch].
sealed class QuizFetchResult {
  const QuizFetchResult();
}

/// The quiz was fetched and parsed.
final class QuizFetched extends QuizFetchResult {
  /// Creates the result.
  const QuizFetched(this.quiz);

  /// The published quiz.
  final QuizDocument quiz;
}

/// The quiz does not exist or is not published (404).
final class QuizNotPublished extends QuizFetchResult {
  /// Creates the result.
  const QuizNotPublished();
}

/// The server sent a document this package version cannot read.
final class QuizFetchInvalid extends QuizFetchResult {
  /// Creates the result.
  const QuizFetchInvalid(this.message);

  /// What was wrong with the document.
  final String message;
}

/// The server could not be reached or answered with an unexpected status.
final class QuizFetchUnavailable extends QuizFetchResult {
  /// Creates the result.
  const QuizFetchUnavailable();
}

/// The result of [QuizClient.submit].
sealed class QuizSubmitResult {
  const QuizSubmitResult();
}

/// The answers are stored.
final class QuizAccepted extends QuizSubmitResult {
  /// Creates the result.
  const QuizAccepted({required this.complete});

  /// Whether this send was marked as the last one.
  final bool complete;
}

/// The quiz does not exist or is not published any more (404).
final class QuizSubmitNotPublished extends QuizSubmitResult {
  /// Creates the result.
  const QuizSubmitNotPublished();
}

/// The sent version is not the published one (409): fetch the quiz again.
final class QuizVersionMismatch extends QuizSubmitResult {
  /// Creates the result.
  const QuizVersionMismatch({this.publishedVersion});

  /// The version that is published now, when the server named it.
  final int? publishedVersion;
}

/// The server rejected the answers (400).
final class QuizRejected extends QuizSubmitResult {
  /// Creates the result.
  const QuizRejected({this.problems = const []});

  /// What the server listed as wrong.
  final List<String> problems;
}

/// The server could not be reached or answered with an unexpected status.
final class QuizSubmitUnavailable extends QuizSubmitResult {
  /// Creates the result.
  const QuizSubmitUnavailable();
}
