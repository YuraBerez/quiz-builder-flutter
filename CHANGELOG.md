# Changelog

All notable changes are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [Unreleased]

Nothing yet.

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
