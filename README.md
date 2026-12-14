# fast_equatable_lint

Lint rules for classes using [fast_equatable](https://pub.dev/packages/fast_equatable). They validate that every instance field of a `FastEquatable` class is listed in the `hashParameters` getter.

This is a Dart [analyzer plugin](https://pub.dev/packages/analysis_server_plugin). Diagnostics show up in your IDE **and** on the command line via `dart analyze` / `flutter analyze`, and the rules ship with quick fixes.

Originally a fork of [equatable_lint](https://pub.dev/packages/equatable_lint), adapted for `fast_equatable`.

## Requirements

Dart 3.11 or later, which `analyzer` ^14.2.0 requires.

## Setup

Add the plugin to the top-level `plugins` section of your `analysis_options.yaml`:

```yaml
plugins:
  fast_equatable_lint: ^3.0.0
```

That is the whole setup. Two things worth knowing:

- **No `pubspec.yaml` entry is needed.** The analysis server resolves plugin packages on its own, in a synthetic package separate from your app. Do not add `fast_equatable_lint` to your `dependencies` or `dev_dependencies`.
- **It must go in the root package or workspace `analysis_options.yaml`.** Plugins cannot be enabled or configured in a nested analysis options file. In a monorepo, put it in the file at the workspace root.

After any change to the `plugins` section, **restart the Dart Analysis Server** (in VS Code: *Dart: Restart Analysis Server*). Changes are not picked up otherwise.

Both rules are registered as warning rules, so they are enabled by default and need no `diagnostics` section. Their diagnostics are reported with `info` severity.

## Rules

### `missing_field_in_equatable_props`

Reports a non-static instance field of a `FastEquatable` class that is missing from `hashParameters`. Static fields and getters are ignored.

```dart
class Example with FastEquatable {
  Example({this.field});

  final String? field; // ← reported: not in hashParameters

  @override
  List<Object?> get hashParameters => [];
}
```

Quick fixes:

- Add the field to `hashParameters`
- Add every missing field to `hashParameters`
- Create a `hashParameters` override containing the field
- Create a `hashParameters` override containing every field

### `always_call_super_props_when_overriding_equatable_props`

Reports a subclass that overrides `hashParameters` without calling `super.hashParameters`, which would silently drop the parent's fields from equality.

```dart
class Child extends Base {
  Child({this.newField});

  final String? newField;

  @override
  List<Object?> get hashParameters => [newField]; // ← reported: drops Base's fields
}
```

Quick fix: rewrite the getter as `super.hashParameters..addAll([...])`.

## Suppressing diagnostics

Plugin diagnostics are suppressed with the plugin name as a prefix:

```dart
// ignore: fast_equatable_lint/missing_field_in_equatable_props

// ignore_for_file: fast_equatable_lint/missing_field_in_equatable_props
```

## CI

`dart analyze` and `flutter analyze` run analyzer plugins, so your existing analyze step reports these rules. Because the diagnostics have `info` severity, `dart analyze` only fails on them with `--fatal-infos`:

```sh
dart analyze --fatal-infos
```

A plugin that fails to load is not always reported: `dart analyze` can print "No issues found!" instead, for example when the plugin's dependencies cannot be resolved against your SDK. After upgrading the SDK or the plugin, check that a known violation is still reported.

## Local development

To test a local checkout against a project, point the plugin at its path:

```yaml
plugins:
  fast_equatable_lint:
    path: ../fast_equatable_lint
```

Restart the analysis server to pick up source changes; a `path` plugin is not rebuilt automatically while the server is running. If you suspect a stale build, remove the plugin cache with `rm -rf ~/.dartServer/.plugin_manager` and let it regenerate.

The `example/` directory is wired up this way. Run `cd example && dart pub get && dart analyze` to exercise the rules.
