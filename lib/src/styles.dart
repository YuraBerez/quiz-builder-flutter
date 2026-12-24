/// Style objects for the option tiles and the progress header.
library;

// The package stays on the flutter/material compatibility layer on purpose:
// its public API must match the types of host apps that have not migrated to
// material_ui yet.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'model.dart';

/// The look of the selection mark of an option tile.
enum QuizSelectionMark {
  /// The Material checkbox (multiple choice) or radio (single choice) icon.
  /// This is the default.
  material,

  /// A rounded square that fills and shows a check when selected; the same
  /// mark for single and multiple choice. Configure it with
  /// [QuizOptionStyle.markSize], [QuizOptionStyle.markRadius] and the mark
  /// colors.
  roundedSquare,
}

/// Where the selection mark sits in an option tile.
enum QuizMarkPosition {
  /// Before the label.
  leading,

  /// After the label.
  trailing,
}

/// Builds the leading widget of an option tile, for example an icon.
///
/// Return `null` for an option without one. [selected] is true while the
/// option is chosen.
typedef QuizOptionLeadingBuilder =
    Widget? Function(BuildContext context, QuizOption option, bool selected);

/// Styles the option tiles of a choice step.
///
/// Every field is optional; what is not set keeps the default look (a card
/// with a Material checkbox or radio icon before the label). Set it on
/// [QuizBuilderTheme.optionStyle]:
///
/// ```dart
/// QuizBuilderTheme(
///   optionStyle: QuizOptionStyle(
///     selectionMark: QuizSelectionMark.roundedSquare,
///     borderRadius: BorderRadius.all(Radius.circular(16)),
///     leadingBuilder: (context, option, selected) =>
///         icons[option.key] == null ? null : Icon(icons[option.key]),
///   ),
/// )
/// ```
@immutable
class QuizOptionStyle {
  /// Creates the style; unset fields keep the defaults.
  const QuizOptionStyle({
    this.leadingBuilder,
    this.selectionMark = QuizSelectionMark.material,
    this.markPosition,
    this.markSize,
    this.markRadius,
    this.markColor,
    this.markCheckColor,
    this.markBorderColor,
    this.padding,
    this.borderRadius,
    this.borderColor,
    this.selectedBorderColor,
    this.borderWidth,
  });

  /// Builds an optional leading widget per option (the host maps the option
  /// key to a widget). When it returns a widget, the selection mark moves to
  /// the trailing side unless [markPosition] says otherwise.
  final QuizOptionLeadingBuilder? leadingBuilder;

  /// The look of the selection mark; defaults to [QuizSelectionMark.material].
  final QuizSelectionMark selectionMark;

  /// Where the mark sits. By default it is leading, or trailing when
  /// [leadingBuilder] gives the option a leading widget.
  ///
  /// The default is decided per option: if [leadingBuilder] returns `null`
  /// for some options, their marks stay leading while the others get
  /// trailing marks, so the marks do not line up in one list. Set this field
  /// for a uniform layout. With [QuizMarkPosition.leading] and a leading
  /// widget, the tile shows the mark and then the widget.
  final QuizMarkPosition? markPosition;

  /// The side of the mark in logical pixels; defaults to 24.
  final double? markSize;

  /// The corner radius of a [QuizSelectionMark.roundedSquare]; defaults to 6.
  final double? markRadius;

  /// The fill of a selected [QuizSelectionMark.roundedSquare]; defaults to the
  /// primary color. For [QuizSelectionMark.material] it tints the icon when
  /// selected.
  final Color? markColor;

  /// The color of the check on a selected [QuizSelectionMark.roundedSquare];
  /// defaults to the on-primary color.
  final Color? markCheckColor;

  /// The outline of an unselected [QuizSelectionMark.roundedSquare]; defaults
  /// to the outline color of the theme.
  final Color? markBorderColor;

  /// The padding inside the tile; defaults to the `ListTile` padding.
  final EdgeInsetsGeometry? padding;

  /// The corner radius of the tile. When only a border color is set, the
  /// package default radius of 12 applies; otherwise it follows the card
  /// shape of the theme.
  final BorderRadius? borderRadius;

  /// The border color of an unselected tile; no border by default.
  final Color? borderColor;

  /// The border color of a selected tile; defaults to [borderColor].
  final Color? selectedBorderColor;

  /// The border width; defaults to 1 when a border color is set.
  final double? borderWidth;

  /// A copy with the given fields replaced.
  QuizOptionStyle copyWith({
    QuizOptionLeadingBuilder? leadingBuilder,
    QuizSelectionMark? selectionMark,
    QuizMarkPosition? markPosition,
    double? markSize,
    double? markRadius,
    Color? markColor,
    Color? markCheckColor,
    Color? markBorderColor,
    EdgeInsetsGeometry? padding,
    BorderRadius? borderRadius,
    Color? borderColor,
    Color? selectedBorderColor,
    double? borderWidth,
  }) {
    return QuizOptionStyle(
      leadingBuilder: leadingBuilder ?? this.leadingBuilder,
      selectionMark: selectionMark ?? this.selectionMark,
      markPosition: markPosition ?? this.markPosition,
      markSize: markSize ?? this.markSize,
      markRadius: markRadius ?? this.markRadius,
      markColor: markColor ?? this.markColor,
      markCheckColor: markCheckColor ?? this.markCheckColor,
      markBorderColor: markBorderColor ?? this.markBorderColor,
      padding: padding ?? this.padding,
      borderRadius: borderRadius ?? this.borderRadius,
      borderColor: borderColor ?? this.borderColor,
      selectedBorderColor: selectedBorderColor ?? this.selectedBorderColor,
      borderWidth: borderWidth ?? this.borderWidth,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizOptionStyle &&
          other.leadingBuilder == leadingBuilder &&
          other.selectionMark == selectionMark &&
          other.markPosition == markPosition &&
          other.markSize == markSize &&
          other.markRadius == markRadius &&
          other.markColor == markColor &&
          other.markCheckColor == markCheckColor &&
          other.markBorderColor == markBorderColor &&
          other.padding == padding &&
          other.borderRadius == borderRadius &&
          other.borderColor == borderColor &&
          other.selectedBorderColor == selectedBorderColor &&
          other.borderWidth == borderWidth;

  @override
  int get hashCode => Object.hash(
    leadingBuilder,
    selectionMark,
    markPosition,
    markSize,
    markRadius,
    markColor,
    markCheckColor,
    markBorderColor,
    padding,
    borderRadius,
    borderColor,
    selectedBorderColor,
    borderWidth,
  );
}

/// Builds the back button of the progress header; [onBack] goes one step
/// back and [tooltip] is the localized label (`QuizBuilderStrings.back`) to
/// use as the tooltip or semantic label of the custom button.
typedef QuizBackButtonBuilder =
    Widget Function(BuildContext context, VoidCallback onBack, String tooltip);

/// Formats the step counter, for example `'2 of 7'`; [current] is one-based.
typedef QuizCounterFormat = String Function(int current, int total);

/// Styles the progress header: back button, progress bar and counter.
///
/// Every field is optional; the defaults are an arrow icon button, a 4 px
/// bar with 4 px corners and the counter text of `QuizBuilderStrings`. Set it
/// on [QuizBuilderTheme.progressStyle].
@immutable
class QuizProgressStyle {
  /// Creates the style; unset fields keep the defaults.
  const QuizProgressStyle({
    this.backBuilder,
    this.barHeight,
    this.barRadius,
    this.trackColor,
    this.counterStyle,
    this.counterFormat,
    this.sideWidth,
  });

  /// Builds the back button; shown only where a step back is possible. It
  /// replaces the default arrow button, including its `quiz-back` key, so
  /// give the widget its own key if tests need one.
  final QuizBackButtonBuilder? backBuilder;

  /// The bar height in logical pixels; defaults to 4.
  final double? barHeight;

  /// The bar corner radius; defaults to 4.
  final double? barRadius;

  /// The color of the unfilled part of the bar; defaults to the theme's.
  final Color? trackColor;

  /// The counter text style; defaults to the step text style.
  final TextStyle? counterStyle;

  /// Formats the counter; defaults to the text of `QuizBuilderStrings`.
  final QuizCounterFormat? counterFormat;

  /// The width reserved for the back button and for the counter; defaults
  /// to 48.
  final double? sideWidth;

  /// A copy with the given fields replaced.
  QuizProgressStyle copyWith({
    QuizBackButtonBuilder? backBuilder,
    double? barHeight,
    double? barRadius,
    Color? trackColor,
    TextStyle? counterStyle,
    QuizCounterFormat? counterFormat,
    double? sideWidth,
  }) {
    return QuizProgressStyle(
      backBuilder: backBuilder ?? this.backBuilder,
      barHeight: barHeight ?? this.barHeight,
      barRadius: barRadius ?? this.barRadius,
      trackColor: trackColor ?? this.trackColor,
      counterStyle: counterStyle ?? this.counterStyle,
      counterFormat: counterFormat ?? this.counterFormat,
      sideWidth: sideWidth ?? this.sideWidth,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizProgressStyle &&
          other.backBuilder == backBuilder &&
          other.barHeight == barHeight &&
          other.barRadius == barRadius &&
          other.trackColor == trackColor &&
          other.counterStyle == counterStyle &&
          other.counterFormat == counterFormat &&
          other.sideWidth == sideWidth;

  @override
  int get hashCode => Object.hash(
    backBuilder,
    barHeight,
    barRadius,
    trackColor,
    counterStyle,
    counterFormat,
    sideWidth,
  );
}
