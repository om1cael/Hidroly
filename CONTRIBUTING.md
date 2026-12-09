# Contributing to Hidroly

Thank you for your interest in contributing to Hidroly! Every contribution, big or small, is greatly appreciated.

## Development Setup
Install [FVM](https://fvm.app/) and the Android SDK. The Flutter SDK version is configured in [.fvmrc](.fvmrc). From the repository root, install the configured SDK and run:

```sh
fvm install
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter analyze
fvm flutter test
```

Generated files such as `.g.dart` and `.freezed.dart` are checked in. If your change affects generated code, rerun the build runner and include the updated generated files in your pull request. CI runs the same analysis and test checks on pull requests.

## Codebase Map
- `lib/core/`: shared domain models, database and repositories, navigation, and common UI.
- `lib/features/`: feature-specific code, generally organized into `domain`, `data`, and `ui` layers.
- `lib/infra/`: integrations with Android and platform services, including notifications and Health Connect.
- `test/`: tests organized to mirror the corresponding `lib/` areas.

## Code Contributions
1. Always work on a separate branch: `git checkout -b <feature-name>`.
2. Use [Conventional Commits](https://gist.github.com/qoomon/5dfcdf8eec66a051ecd85625518cfd13) for all commit messages.
3. Add or update tests for behavior you change, then run `fvm flutter analyze` and `fvm flutter test`.
4. Clearly describe **all** your changes in the pull request.
5. Write clean, readable code, following good practices and keeping things well organized.

## Bug Reports & Feedback
When opening an issue for a bug or suggestion, please use the provided template. This helps us understand and address the problem more efficiently.

## Translations
We currently use [Weblate](https://hosted.weblate.org/projects/hidroly/) for translations. 

You can also contribute by creating the appropriate localization file in the [translations](https://github.com/om1cael/Hidroly/tree/main/assets/translations) folder. If you contribute this way, please be sure to follow the [Code Contributions](#code-contributions) guideline.
