import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quiz_builder_flutter/quiz_builder_flutter.dart';

import 'support/documents.dart';

void main() {
  QuizClient client(
    Future<http.Response> Function(http.Request request) handler, {
    Map<String, String> headers = const {},
  }) => QuizClient(
    endpoint: Uri.parse('https://api.example.com/quiz/'),
    httpClient: MockClient(handler),
    headers: headers,
  );

  group('fetch', () {
    test('GETs {endpoint}/{quizKey} and parses a 200', () async {
      late http.Request seen;
      final result = await client((request) async {
        seen = request;
        return http.Response(
          jsonEncode(fullDocumentJson()),
          200,
          headers: {'content-type': 'application/json'},
        );
      }).fetch('onboarding');

      expect(seen.method, 'GET');
      expect(seen.url, Uri.parse('https://api.example.com/quiz/onboarding'));
      final fetched = result as QuizFetched;
      expect(fetched.quiz.quizKey, 'onboarding');
      expect(fetched.quiz.steps, hasLength(4));
    });

    test('sends the extra headers and escapes the quiz key', () async {
      late http.Request seen;
      await client((request) async {
        seen = request;
        return http.Response('', 404);
      }, headers: {'X-Api-Key': 'k'}).fetch('a b');

      expect(seen.headers['X-Api-Key'], 'k');
      expect(seen.url.path, '/quiz/a%20b');
    });

    test('404 is QuizNotPublished', () async {
      expect(
        await client((_) async => http.Response('', 404)).fetch('q'),
        isA<QuizNotPublished>(),
      );
    });

    test('an unreadable document is QuizFetchInvalid', () async {
      final result = await client(
        (_) async => http.Response('{"schemaVersion": 9}', 200),
      ).fetch('q');
      expect(result, isA<QuizFetchInvalid>());
    });

    test('a 500 and a network error are QuizFetchUnavailable', () async {
      expect(
        await client((_) async => http.Response('', 500)).fetch('q'),
        isA<QuizFetchUnavailable>(),
      );
      expect(
        await client(
          (_) async => throw http.ClientException('refused'),
        ).fetch('q'),
        isA<QuizFetchUnavailable>(),
      );
    });
  });

  group('submit', () {
    Future<QuizSubmitResult> submit(
      Future<http.Response> Function(http.Request request) handler, {
      bool complete = true,
    }) => client(handler).submit(
      quizKey: 'onboarding',
      clientId: 'cid',
      version: 3,
      answers: const {
        'plan': 'free',
        'topics': ['a', 'b'],
        'level': 5,
      },
      complete: complete,
    );

    test('POSTs the AdminKit.Quiz answers body and takes a 200', () async {
      late http.Request seen;
      final result = await submit((request) async {
        seen = request;
        return http.Response('{"version":3,"complete":true}', 200);
      });

      expect(seen.method, 'POST');
      expect(
        seen.url,
        Uri.parse('https://api.example.com/quiz/onboarding/answers'),
      );
      expect(seen.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(seen.body), {
        'clientId': 'cid',
        'version': 3,
        'answers': {
          'plan': 'free',
          'topics': ['a', 'b'],
          'level': 5,
        },
        'complete': true,
      });
      expect((result as QuizAccepted).complete, isTrue);
    });

    test('sends complete: false for a partial save', () async {
      late http.Request seen;
      await submit((request) async {
        seen = request;
        return http.Response('{}', 200);
      }, complete: false);
      expect(jsonDecode(seen.body), containsPair('complete', false));
    });

    test('404 is QuizSubmitNotPublished', () async {
      expect(
        await submit((_) async => http.Response('', 404)),
        isA<QuizSubmitNotPublished>(),
      );
    });

    test('409 carries the published version', () async {
      final result = await submit(
        (_) async => http.Response('{"publishedVersion":4}', 409),
      );
      expect((result as QuizVersionMismatch).publishedVersion, 4);
    });

    test('400 carries the problems', () async {
      final result = await submit(
        (_) async => http.Response('{"problems":["unknown field"]}', 400),
      );
      expect((result as QuizRejected).problems, ['unknown field']);
    });

    test('a 500 and a network error are QuizSubmitUnavailable', () async {
      expect(
        await submit((_) async => http.Response('', 500)),
        isA<QuizSubmitUnavailable>(),
      );
      expect(
        await submit((_) async => throw http.ClientException('refused')),
        isA<QuizSubmitUnavailable>(),
      );
    });
  });
}
