import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quiz_builder_flutter/quiz_builder_flutter.dart';

import 'support/documents.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required Future<http.Response> Function(http.Request request) handler,
    VoidCallback? onCompleted,
    VoidCallback? onNotPublished,
    VoidCallback? onSkip,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizView.endpoint(
            endpoint: Uri.parse('https://api.example.com/quiz'),
            httpClient: MockClient(handler),
            quizKey: 'onboarding',
            clientId: 'cid',
            onCompleted: onCompleted ?? () {},
            onNotPublished: onNotPublished,
            onSkip: onSkip,
          ),
        ),
      ),
    );
  }

  http.Response ok({int version = 3}) => http.Response(
    jsonEncode(fullDocumentJson(version: version)),
    200,
    headers: {'content-type': 'application/json'},
  );

  testWidgets('loads the quiz from the URL and renders the first step', (
    tester,
  ) async {
    await pump(tester, handler: (_) async => ok());

    expect(find.byKey(const ValueKey('quiz-loading')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
  });

  testWidgets('a not published quiz calls onNotPublished', (tester) async {
    var notPublished = 0;
    await pump(
      tester,
      handler: (_) async => http.Response('', 404),
      onNotPublished: () => notPublished++,
    );
    await tester.pump(); // The fetch runs; the spinner then stays up.
    await tester.pump();
    expect(notPublished, 1);
  });

  testWidgets('an unreachable server shows retry, and retry loads', (
    tester,
  ) async {
    var calls = 0;
    await pump(
      tester,
      handler: (_) async {
        calls++;
        if (calls == 1) throw http.ClientException('refused');
        return ok();
      },
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load the quiz.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('quiz-load-retry')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
  });

  testWidgets('completing the quiz submits and calls onCompleted once', (
    tester,
  ) async {
    var completed = 0;
    http.Request? submitRequest;
    await pump(
      tester,
      handler: (request) async {
        if (request.method == 'POST') {
          submitRequest = request;
          return http.Response('{"version":3,"complete":true}', 200);
        }
        return ok();
      },
      onCompleted: () => completed++,
    );
    await tester.pumpAndSettle();

    final next = find.byKey(const ValueKey('quiz-next'));
    await tester.tap(next); // Info.
    await tester.pumpAndSettle();
    await tester.tap(find.text('Free'));
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(find.text('B'));
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(next); // Slider, untouched.
    await tester.pump(); // The submit runs; the spinner then stays up.
    await tester.pump();

    expect(completed, 1);
    final body = jsonDecode(submitRequest!.body) as Map<String, Object?>;
    expect(body['clientId'], 'cid');
    expect(body['version'], 3);
    expect(body['complete'], true);
    expect(body['answers'], {
      'plan': 'free',
      'topics': ['b'],
      'level': 5,
    });
  });

  testWidgets('a republished quiz is fetched again and starts over', (
    tester,
  ) async {
    var fetches = 0;
    await pump(
      tester,
      handler: (request) async {
        if (request.method == 'POST') {
          return http.Response('{"publishedVersion":4}', 409);
        }
        fetches++;
        return ok(version: fetches == 1 ? 3 : 4);
      },
    );
    await tester.pumpAndSettle();

    final next = find.byKey(const ValueKey('quiz-next'));
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Free'));
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(find.text('A'));
    await tester.pump();
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(next); // Finish → 409.
    await tester.pumpAndSettle();

    expect(fetches, 2);
    expect(find.byKey(const ValueKey('quiz-changed')), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget); // Starts over.
  });
}
