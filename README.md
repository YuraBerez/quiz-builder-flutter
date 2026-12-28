# quiz_builder_flutter

Flutter client for [AdminKit.Quiz](https://github.com/YuraBerez/admin-kit-dotnet): give it the URL of a
host's quiz endpoints and it fetches the published quiz, renders its steps and submits the answers.
An admin builds the quiz in the AdminKit panel; this package shows it in the app, styled by the app.

- Four step types: info, single choice, multiple choice, slider — with optional background images.
- The flow rules built in: a choice question needs a selection, an untouched slider answers with its
  midpoint, a failed submit offers retry/back/skip, a republished quiz is fetched again and starts over.
- Styled by the host: everything resolves from your `ThemeData`; a `QuizBuilderTheme` extension and
  the exported step widgets take it further. Texts are a `QuizBuilderStrings` you can localize.
- No state of its own beyond the screen: you keep the client id and the done flag, so the quiz shows
  exactly until the answers were accepted.

## Usage

The host maps the endpoints with `MapQuizEndpoints()` of the
[`AdminKit.Quiz`](https://www.nuget.org/packages/AdminKit.Quiz) NuGet package. Point the view at them:

```dart
QuizView.endpoint(
  endpoint: Uri.parse('https://api.example.com/quiz'),
  quizKey: 'onboarding',
  clientId: clientId, // QuizClientId.generate() once, stored on the device.
  onCompleted: () => finishOnboarding(),
  onNotPublished: () => finishOnboarding(), // Nothing published: move on.
  onSkip: () => finishOnboardingForThisLaunch(),
)
```

`onCompleted` fires once after the server accepted the answers — persist your "done" flag there and
nowhere else. The same `clientId` sent later (for example with a registration) lets the backend attach
the answers to the new account.

### Pieces instead of the whole view

`QuizClient` (fetch and submit, typed results), `QuizFlow` (the step-by-step screen over a fetched
`QuizDocument`) and the step widgets (`QuizStepBackground`, `QuizStepHeader`, `QuizChoiceOptions`,
`QuizSliderInput`, `QuizProgressHeader`) are exported for a custom loading strategy or layout.

### Styling

Without configuration the quiz uses your theme's text styles, colors and button styles. To restyle it,
register the extension:

```dart
ThemeData(
  extensions: const [
    QuizBuilderTheme(
      imageScrim: Colors.black54,
      stepPadding: EdgeInsets.all(32),
    ),
  ],
)
```

#### Option tiles and progress header

Both are optional and additive; unset fields keep the default look.

```dart
QuizBuilderTheme(
  optionStyle: QuizOptionStyle(
    // Rounded-square check instead of the Material checkbox or radio.
    selectionMark: QuizSelectionMark.roundedSquare,
    markSize: 24,
    markRadius: 8,
    borderRadius: BorderRadius.circular(16),
    borderColor: Colors.black12,
    // The host maps an option key to any widget; the mark moves to the trailing side.
    leadingBuilder: (context, option, selected) => icons[option.key],
  ),
  progressStyle: QuizProgressStyle(
    barHeight: 8,
    barRadius: 8,
    counterFormat: (current, total) => '$current of $total',
    backBuilder: (context, onBack) => MyBackButton(onPressed: onBack),
  ),
)
```

See `example/` for both the default and a custom style.

#### Step counter, progress track and exit

```dart
QuizBuilderTheme(
  // The step counter text; defaults to the ambient label style.
  stepCounterStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
  progressTrackColor: Colors.black12,
  progressBarHeight: 6,
)
```

`QuizFlow.onExit` adds a back arrow on step 1 that calls your callback instead of navigating, for
example to pop the route. The arrow is hidden while a submit runs. The flow does not intercept the
system back gesture; wrap the screen in `PopScope` if that gesture should also reach `onExit`.

## Options

Each option of a choice step is a `QuizOption`:

| Field       | Type     | Default  | Meaning |
| ----------- | -------- | -------- | ------- |
| `key`       | `String` | required | The stable key stored as the answer value. |
| `label`     | `String` | required | The text shown to the user. |
| `exclusive` | `bool`   | `false`  | Multiple choice only: selecting it clears all other selections, and selecting any other option clears it (for example a "None of these" option). |

## Answers

The submitted document maps each question's `fieldKey` to an option key (single choice), a list of
option keys (multiple choice) or a whole number (slider) — the shape `AdminKit.Quiz` validates and
hands to the host's `IQuizAnswersHandler`.

## License

[MIT](LICENSE).
