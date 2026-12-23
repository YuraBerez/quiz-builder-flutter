/// The building blocks of one quiz screen; compose them for a custom flow.
library;

// The package stays on the flutter/material compatibility layer on purpose:
// its public API (ThemeExtension, ThemeData, ButtonStyle) must match the types
// of host apps that have not migrated to material_ui yet. The import is
// deprecated upstream; the 0.2.0 release migrates together with the ecosystem.
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../model.dart';
import '../theme.dart';

/// The backdrop of a step: the image under a scrim, or nothing.
///
/// A failed image falls back to the plain background, and the scrim keeps
/// the content readable while the image loads.
class QuizStepBackground extends StatelessWidget {
  /// Creates the backdrop for [imageUrl] behind [child].
  const QuizStepBackground({
    super.key,
    required this.imageUrl,
    required this.child,
  });

  /// The image of the step; `null` renders [child] alone.
  final String? imageUrl;

  /// The step content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
        ColoredBox(
          color: QuizBuilderTheme.of(context).resolveImageScrim(context),
        ),
        child,
      ],
    );
  }
}

/// The title and the optional text of a step.
class QuizStepHeader extends StatelessWidget {
  /// Creates the header of [step].
  const QuizStepHeader({super.key, required this.step, this.onImage = false});

  /// The step to head.
  final QuizStep step;

  /// True when the header sits on a background image.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final theme = QuizBuilderTheme.of(context);
    final text = step.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          step.title,
          style: theme.resolveTitleStyle(context, onImage: onImage),
        ),
        if (text != null) ...[
          const SizedBox(height: 8),
          Text(text, style: theme.resolveTextStyle(context, onImage: onImage)),
        ],
      ],
    );
  }
}

/// The option tiles of a single or multiple choice step.
///
/// [selected] holds the chosen option keys. A tap on a single-choice step
/// replaces the selection; on a multiple-choice step it toggles the option.
class QuizChoiceOptions extends StatelessWidget {
  /// Creates the option list.
  const QuizChoiceOptions({
    super.key,
    required this.options,
    required this.selected,
    required this.multi,
    required this.onChanged,
  });

  /// The options, in display order.
  final List<QuizOption> options;

  /// The chosen option keys.
  final List<String> selected;

  /// True on a multiple-choice step.
  final bool multi;

  /// Called with the new selection.
  final ValueChanged<List<String>> onChanged;

  void _tap(String key) {
    if (!multi) return onChanged([key]);
    onChanged(
      selected.contains(key)
          ? [
              for (final k in selected)
                if (k != key) k,
            ]
          : [...selected, key],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        for (final option in options)
          _OptionTile(
            key: ValueKey('quiz-option-${option.key}'),
            label: option.label,
            selected: selected.contains(option.key),
            multi: multi,
            onTap: () => _tap(option.key),
          ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.multi,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool multi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final icon = multi
        ? (selected ? Icons.check_box : Icons.check_box_outline_blank)
        : (selected ? Icons.radio_button_checked : Icons.radio_button_off);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        // An own opaque surface, so the label stays readable over an image.
        color: selected ? scheme.primaryContainer : scheme.surface,
        child: ListTile(
          selected: selected,
          selectedColor: scheme.onPrimaryContainer,
          textColor: scheme.onSurface,
          iconColor: scheme.onSurface,
          leading: Icon(icon),
          title: Text(label),
          onTap: onTap,
        ),
      ),
    );
  }
}

/// The slider of a slider step with the value above and the range labels
/// below it.
class QuizSliderInput extends StatelessWidget {
  /// Creates the slider showing [value].
  const QuizSliderInput({
    super.key,
    required this.step,
    required this.value,
    required this.onChanged,
    this.onImage = false,
  });

  /// The step to render.
  final SliderStep step;

  /// The chosen number; an untouched slider shows [SliderStep.defaultValue].
  final int value;

  /// Called with the new number, on the step grid.
  final ValueChanged<int> onChanged;

  /// True when the slider sits on a background image.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final theme = QuizBuilderTheme.of(context);
    final textStyle = theme.resolveTextStyle(context, onImage: onImage);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$value',
          style: theme.resolveTitleStyle(context, onImage: onImage),
        ),
        Slider(
          value: value.toDouble(),
          min: step.min.toDouble(),
          max: step.max.toDouble(),
          divisions: step.divisions > 0 ? step.divisions : null,
          label: '$value',
          onChanged: (v) => onChanged(
            step.min + ((v - step.min) / step.step).round() * step.step,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(step.minLabel ?? '${step.min}', style: textStyle),
            Text(step.maxLabel ?? '${step.max}', style: textStyle),
          ],
        ),
      ],
    );
  }
}

/// The back button, the progress bar and the step counter of the flow.
class QuizProgressHeader extends StatelessWidget {
  /// Creates the header for step [index] (zero-based) of [total].
  const QuizProgressHeader({
    super.key,
    required this.index,
    required this.total,
    required this.canGoBack,
    required this.onBack,
    required this.counterText,
    this.backTooltip = 'Back',
    this.onImage = false,
  });

  /// The zero-based step index.
  final int index;

  /// The number of steps.
  final int total;

  /// Whether the back button shows.
  final bool canGoBack;

  /// Called by the back button.
  final VoidCallback onBack;

  /// The counter next to the bar, for example `'2 / 7'`.
  final String counterText;

  /// The tooltip of the back button.
  final String backTooltip;

  /// True when the header sits on a background image.
  final bool onImage;

  @override
  Widget build(BuildContext context) {
    final theme = QuizBuilderTheme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 48,
          child: canGoBack
              ? IconButton(
                  key: const ValueKey('quiz-back'),
                  icon: const Icon(Icons.arrow_back),
                  tooltip: backTooltip,
                  onPressed: onBack,
                )
              : null,
        ),
        Expanded(
          child: LinearProgressIndicator(
            key: const ValueKey('quiz-progress'),
            value: (index + 1) / total,
            color: theme.resolveProgressColor(context),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(
          width: 48,
          child: Text(
            counterText,
            textAlign: TextAlign.end,
            style: theme.resolveTextStyle(context, onImage: onImage),
          ),
        ),
      ],
    );
  }
}
