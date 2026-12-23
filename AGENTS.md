# AGENTS.md — rules for AI coding agents

This file is the single source of truth for AI assistants that work in this repository.
`CLAUDE.md` imports it.

## Project

`quiz_builder_flutter` is a standalone, open-source Flutter package: the client of the
[AdminKit.Quiz](https://github.com/YuraBerez/admin-kit-dotnet) quiz endpoints. It fetches a published
quiz from a URL, renders its steps and submits the answers, styled by the host app. It has no
dependency on, and no knowledge of, any application that uses it.

## Hard rules

- **No external project references.** Code, comments, docs, test fixtures, commit messages, pull
  request and issue text, and package metadata must not mention any application, company project,
  private repository, internal ticket, cloud resource name or business detail. Use neutral
  placeholders (`example.com`, `onboarding`). CI rejects forbidden content.
- **Commit identity.** Every commit uses the maintainer's configured `user.name` and `user.email`.
  No commit or pull request names an AI assistant as a co-author (`Co-Authored-By: ...`) or adds a
  "Generated with" line.
- **No secrets.** Never commit keys, tokens, real URLs of running hosts or real user data.
- **Public API is a contract.** Every public member has a doc comment (`public_member_api_docs` is
  on). Breaking changes go in `CHANGELOG.md` and follow SemVer. Keep what a host does not need
  in `lib/src/` unexported.
- **The wire format is AdminKit.Quiz's.** The snapshot document (schema version 1) and the answers
  body are defined by the `AdminKit.Quiz` NuGet package; change nothing about them here without a
  matching change there.

## Workflow

1. Branch from `main`; open a pull request into `main`.
2. Write tests first for new behavior: parsing, client and widget tests.
3. Run the local gate before you push. It must print `check passed`:

   ```bash
   scripts/check.sh
   ```

   Set `FORBIDDEN_PATTERNS` to also run the content check.
4. Add a `CHANGELOG.md` entry under `[Unreleased]`.

## Layout

```text
lib/quiz_builder_flutter.dart   the public exports
lib/src/model.dart              the snapshot document and its parser
lib/src/client.dart             QuizClient and the typed results
lib/src/client_id.dart          the anonymous client id
lib/src/theme.dart              QuizBuilderTheme (ThemeExtension)
lib/src/strings.dart            QuizBuilderStrings
lib/src/widgets/                QuizView, QuizFlow and the step widgets
test/                           mirror of lib/, plus test/support/
scripts/check.sh                the full local gate
scripts/check-content.sh        forbidden-content check used by CI
```

## CI

`.github/workflows/ci.yml` runs on GitHub-hosted Linux runners: format, analyze
(`--fatal-infos`), tests with coverage (minimum 85 %), and the content check. All are required on
`main`. Actions are pinned to a commit SHA. A release to pub.dev is manual (the maintainer runs
`dart pub publish`).
