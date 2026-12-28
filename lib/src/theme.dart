/// Styling of the quiz widgets.
library;

// The package stays on the flutter/material compatibility layer on purpose:
// its public API (ThemeExtension, ThemeData, ButtonStyle) must match the types
// of host apps that have not migrated to material_ui yet. The import is
// deprecated upstream; the 0.2.0 release migrates together with the ecosystem.
// ignore_for_file: deprecated_member_use
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'styles.dart';

/// Styles the quiz widgets as a `ThemeExtension`.
///
/// Every field is optional: what is not set resolves from the ambient
/// [ThemeData], so the quiz follows the host app's colors and typography out
/// of the box. Register an instance on the host theme to restyle it:
///
/// ```dart
/// ThemeData(
///   extensions: const [
///     QuizBuilderTheme(imageScrim: Colors.black45),
///   ],
/// )
/// ```
@immutable
class QuizBuilderTheme extends ThemeExtension<QuizBuilderTheme> {
  /// Creates the theme; unset fields resolve from the ambient [ThemeData].
  const QuizBuilderTheme({
    this.titleStyle,
    this.textStyle,
    this.onImageColor,
    this.imageScrim,
    this.stepPadding,
    this.primaryButtonStyle,
    this.secondaryButtonStyle,
    this.progressColor,
    this.optionStyle,
    this.progressStyle,
    this.stepCounterStyle,
    this.progressTrackColor,
    this.progressBarHeight,
  });

  /// The style of the step title.
  final TextStyle? titleStyle;

  /// The style of the step text and the options.
  final TextStyle? textStyle;

  /// The foreground color on a background image.
  final Color? onImageColor;

  /// The scrim laid over a background image so the text stays readable.
  final Color? imageScrim;

  /// The padding around the step content.
  final EdgeInsets? stepPadding;

  /// The style of the Next and Finish buttons.
  final ButtonStyle? primaryButtonStyle;

  /// The style of the Back, Retry and Skip buttons.
  final ButtonStyle? secondaryButtonStyle;

  /// The color of the progress bar.
  final Color? progressColor;

  /// The style of the option tiles; unset keeps the default look.
  ///
  /// [lerp] switches to the other value at the midpoint (`t < 0.5`).
  final QuizOptionStyle? optionStyle;

  /// The style of the progress header; unset keeps the default look.
  ///
  /// [lerp] switches to the other value at the midpoint (`t < 0.5`).
  final QuizProgressStyle? progressStyle;

  /// The style of the step counter (`2 / 7`); unset resolves to the label
  /// style of the ambient theme, smaller than [textStyle].
  final TextStyle? stepCounterStyle;

  /// The color of the progress bar track; unset resolves from the ambient
  /// theme.
  final Color? progressTrackColor;

  /// The height of the progress bar in logical pixels; unset resolves to 4.
  final double? progressBarHeight;

  /// The theme from the context, or an all-defaults one.
  static QuizBuilderTheme of(BuildContext context) =>
      Theme.of(context).extension<QuizBuilderTheme>() ??
      const QuizBuilderTheme();

  @override
  QuizBuilderTheme copyWith({
    TextStyle? titleStyle,
    TextStyle? textStyle,
    Color? onImageColor,
    Color? imageScrim,
    EdgeInsets? stepPadding,
    ButtonStyle? primaryButtonStyle,
    ButtonStyle? secondaryButtonStyle,
    Color? progressColor,
    QuizOptionStyle? optionStyle,
    QuizProgressStyle? progressStyle,
    TextStyle? stepCounterStyle,
    Color? progressTrackColor,
    double? progressBarHeight,
  }) {
    return QuizBuilderTheme(
      titleStyle: titleStyle ?? this.titleStyle,
      textStyle: textStyle ?? this.textStyle,
      onImageColor: onImageColor ?? this.onImageColor,
      imageScrim: imageScrim ?? this.imageScrim,
      stepPadding: stepPadding ?? this.stepPadding,
      primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
      secondaryButtonStyle: secondaryButtonStyle ?? this.secondaryButtonStyle,
      progressColor: progressColor ?? this.progressColor,
      optionStyle: optionStyle ?? this.optionStyle,
      progressStyle: progressStyle ?? this.progressStyle,
      stepCounterStyle: stepCounterStyle ?? this.stepCounterStyle,
      progressTrackColor: progressTrackColor ?? this.progressTrackColor,
      progressBarHeight: progressBarHeight ?? this.progressBarHeight,
    );
  }

  @override
  QuizBuilderTheme lerp(ThemeExtension<QuizBuilderTheme>? other, double t) {
    if (other is! QuizBuilderTheme) return this;
    return QuizBuilderTheme(
      titleStyle: TextStyle.lerp(titleStyle, other.titleStyle, t),
      textStyle: TextStyle.lerp(textStyle, other.textStyle, t),
      onImageColor: Color.lerp(onImageColor, other.onImageColor, t),
      imageScrim: Color.lerp(imageScrim, other.imageScrim, t),
      stepPadding: EdgeInsets.lerp(stepPadding, other.stepPadding, t),
      primaryButtonStyle: t < 0.5
          ? primaryButtonStyle
          : other.primaryButtonStyle,
      secondaryButtonStyle: t < 0.5
          ? secondaryButtonStyle
          : other.secondaryButtonStyle,
      progressColor: Color.lerp(progressColor, other.progressColor, t),
      optionStyle: t < 0.5 ? optionStyle : other.optionStyle,
      progressStyle: t < 0.5 ? progressStyle : other.progressStyle,
      stepCounterStyle: TextStyle.lerp(
        stepCounterStyle,
        other.stepCounterStyle,
        t,
      ),
      progressTrackColor: Color.lerp(
        progressTrackColor,
        other.progressTrackColor,
        t,
      ),
      progressBarHeight: lerpDouble(
        progressBarHeight,
        other.progressBarHeight,
        t,
      ),
    );
  }

  /// The title style: [titleStyle], the headline of the ambient theme, and
  /// [onImageColor] (or white) over an image.
  TextStyle resolveTitleStyle(BuildContext context, {required bool onImage}) {
    final base =
        titleStyle ??
        Theme.of(context).textTheme.headlineMedium ??
        const TextStyle(fontSize: 28);
    return onImage ? base.copyWith(color: _onImage(context)) : base;
  }

  /// The text style: [textStyle], the body of the ambient theme, and
  /// [onImageColor] (or white) over an image.
  TextStyle resolveTextStyle(BuildContext context, {required bool onImage}) {
    final base =
        textStyle ??
        Theme.of(context).textTheme.bodyLarge ??
        const TextStyle(fontSize: 16);
    return onImage ? base.copyWith(color: _onImage(context)) : base;
  }

  /// The scrim over a background image; defaults to 40 % black.
  Color resolveImageScrim(BuildContext context) =>
      imageScrim ?? Colors.black.withValues(alpha: 0.4);

  /// The padding around the step content; defaults to 24 on every side.
  EdgeInsets resolveStepPadding(BuildContext context) =>
      stepPadding ?? const EdgeInsets.all(24);

  /// The progress bar color; defaults to the theme's primary color.
  Color resolveProgressColor(BuildContext context) =>
      progressColor ?? Theme.of(context).colorScheme.primary;

  /// The step counter style: [stepCounterStyle], the label style of the
  /// ambient theme, and [onImageColor] (or white) over an image.
  TextStyle resolveStepCounterStyle(
    BuildContext context, {
    required bool onImage,
  }) {
    final base =
        stepCounterStyle ??
        Theme.of(context).textTheme.labelMedium ??
        const TextStyle(fontSize: 12);
    return onImage ? base.copyWith(color: _onImage(context)) : base;
  }

  /// The progress track color; defaults to the ambient progress indicator
  /// theme, then the secondary container color.
  Color resolveProgressTrackColor(BuildContext context) =>
      progressTrackColor ??
      ProgressIndicatorTheme.of(context).linearTrackColor ??
      Theme.of(context).colorScheme.secondaryContainer;

  /// The progress bar height; defaults to the ambient progress indicator
  /// theme, then 4.
  double resolveProgressBarHeight(BuildContext context) =>
      progressBarHeight ??
      ProgressIndicatorTheme.of(context).linearMinHeight ??
      4;

  /// The option tile style; defaults to an all-defaults one.
  QuizOptionStyle resolveOptionStyle(BuildContext context) =>
      optionStyle ?? const QuizOptionStyle();

  /// The progress header style; defaults to an all-defaults one.
  QuizProgressStyle resolveProgressStyle(BuildContext context) =>
      progressStyle ?? const QuizProgressStyle();

  /// The shape of an option tile, or `null` to keep the card shape of the
  /// ambient theme.
  ///
  /// The package default corner radius is 12 when only a border color is set.
  /// With [withBorder] false the shape keeps the radius but has no border:
  /// use it for the inner `ListTile` so the border is painted once, by the
  /// card.
  ShapeBorder? resolveOptionShape(
    BuildContext context, {
    required bool selected,
    bool withBorder = true,
  }) {
    final style = resolveOptionStyle(context);
    final color = selected
        ? (style.selectedBorderColor ?? style.borderColor)
        : style.borderColor;
    if (style.borderRadius == null && color == null) return null;
    return RoundedRectangleBorder(
      borderRadius: style.borderRadius ?? BorderRadius.circular(12),
      side: color == null || !withBorder
          ? BorderSide.none
          : BorderSide(color: color, width: style.borderWidth ?? 1),
    );
  }

  Color _onImage(BuildContext context) => onImageColor ?? Colors.white;
}
