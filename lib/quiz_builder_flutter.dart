/// Flutter client for AdminKit.Quiz.
///
/// Give [QuizView] the URL of the quiz endpoints and a quiz key: it fetches
/// the published quiz, renders its steps and submits the answers. Use
/// [QuizClient] and [QuizFlow] directly for your own loading or submit logic,
/// and [QuizBuilderTheme] (a `ThemeExtension`) or the step view widgets to
/// restyle it.
library;

export 'src/client.dart';
export 'src/client_id.dart';
export 'src/model.dart';
export 'src/strings.dart';
export 'src/styles.dart';
export 'src/theme.dart';
export 'src/widgets/quiz_flow.dart';
export 'src/widgets/quiz_view.dart';
export 'src/widgets/step_views.dart';
