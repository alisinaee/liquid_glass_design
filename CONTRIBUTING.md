# Contributing

Thanks for helping.

## Set up

Flutter 3.41 or newer.

```bash
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
flutter test
(cd example && flutter pub get && flutter analyze && flutter test)
```

## Rules for every change

1. **Every renderer still works.** A change in the look has to hold with Impeller, in a `GlassScene`, as a blur and as a solid surface.
2. **No new dependency.**
3. **Nothing throws into the host app** when a shader cannot load.
4. **Changelog in the same pull request**, under `## Unreleased`.
5. Every public symbol has a dartdoc comment.

## Release

Set `version:` in `pubspec.yaml`, date the changelog, and push a tag such as `v0.1.1`. The release workflow publishes it after the owner approves the run. The first version is published once by hand.
