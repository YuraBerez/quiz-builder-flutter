# Changelog

All notable changes are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.4.0] - 2026-12-28

### Added

- `QuizBuilderTheme.stepCounterStyle`: the text style of the step counter, which no longer uses
  the lead text style; it defaults to the label style of the ambient theme.
- `QuizBuilderTheme.progressTrackColor` and `QuizBuilderTheme.progressBarHeight`, with
  ThemeData-derived defaults. `QuizProgressStyle` values still win when set.
- `QuizFlow.onExit`: when set, step 1 shows the back arrow and calls it. Without it nothing
  changes.

### Fixed

- With `QuizFlow.onExit` set, step 1 hides the back arrow while the submit runs, instead of
  showing an arrow that did nothing.

## [0.3.0] - 2026-12-26

### Added

- `QuizOption.exclusive` (JSON `exclusive`, default `false`): in a multiple-choice step, selecting an
  exclusive option replaces the whole selection with it, and selecting any other option clears the
  selected exclusive options. Documents without the field parse as before.

### Added

- `QuizOptionStyle` (`QuizBuilderTheme.optionStyle`): a leading widget per option
  (`leadingBuilder`), a rounded-square selection mark (`QuizSelectionMark.roundedSquare`) with
  size, radius and colors, the mark position, and tile padding, radius and border colors.
- `QuizProgressStyle` (`QuizBuilderTheme.progressStyle`): a back button builder, bar height,
  radius and track color, counter text style and format, and the side width.

All new options are optional; the defaults keep the previous look (Material checkbox and radio
icons, a 4 px progress bar), so this is a minor, non-breaking release.

## [0.1.1] - 2026-12-23

### Added

- An example app (`example/`): `QuizFlow` over a hard-coded quiz, with a note on wiring
  `QuizView.endpoint` to a live server.

### Changed

- The package description fits the pub.dev length guideline.
- The deprecated `package:flutter/material.dart` imports carry an explained
  `ignore_for_file`: the package stays on the compatibility layer on purpose, so its
  `ThemeExtension`-based API keeps matching host apps that have not migrated to
  `material_ui` yet. The migration is planned for 0.2.0.

## [0.1.0] - 2026-12-23

### Added

- `QuizView`: fetch a published AdminKit.Quiz from a URL, render it and submit the answers, with
  loading, retry, not-published and republished-while-answering handling.
- `QuizFlow` and the step widgets: info, single choice, multiple choice and slider steps with
  optional background images, progress, back, and the submit-failure screen (retry, back, skip).
- `QuizClient`: `fetch` and `submit` against `MapQuizEndpoints` of AdminKit.Quiz, with typed
  results for not published, version mismatch, rejected answers and an unreachable server.
- `QuizBuilderTheme` (`ThemeExtension`) resolving every style from the host `ThemeData` by
  default, and `QuizBuilderStrings` for the texts.
- `QuizClientId.generate()`: the anonymous client id.
