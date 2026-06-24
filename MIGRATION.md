# Migration: creators-app `AppIcons` → `tabler_icons_pro`

## 0. Add the dependency

```yaml
# creators-app/pubspec.yaml
dependencies:
  tabler_icons_pro:
    path: ../tabler_icons_pro   # adjust relative path
```

Then `flutter pub get`.

## 1. ⚠️ Stroke width default changed (1 → 2)

The old `AppIcons` generator defaulted `strokeWidth = 1`. `tabler_icons_pro`
defaults to **2** (Tabler upstream). Without action every icon gets heavier.

Pick one:

- **Preserve old look (recommended):** set a global default once at app root.
  ```dart
  TablerIconTheme(
    data: const TablerIconThemeData(strokeWidth: 1),
    child: MaterialApp.router(...), // your existing root
  )
  ```
- **Or** change `_defaultStrokeWidth` to `1.0` in
  `tool/generate_icons.dart` and regenerate.

Call sites that already pass an explicit `strokeWidth` are unaffected.

## 2. Rewrite call sites

Icon names are identical (same camelCase), so it's mechanical.

```dart
// before
AppIcons.infoCircle(size: 20, color: x, strokeWidth: 2)
// after
TablerIcon(TablerIcons.infoCircle, size: 20, color: x, strokeWidth: 2)
```

Regex codemod (review every diff — does not handle nested parens):

```
find:    AppIcons\.(\w+)\(
replace: TablerIcon(TablerIcons.$1, 
```

For zero-arg calls this yields a trailing `, )` — clean up, or handle
`AppIcons\.(\w+)\(\)` → `TablerIcon(TablerIcons.$1)` first.

## 3. Replace direct `tabler_icons_next` usages

e.g. `lib/features/chat/presentation/story_viewer_screen.dart`:

```dart
// before
tabler.PlayerPlayFilled(height: 16, color: c, strokeWidth: 0.5)
// after
TablerIcon(TablerIcons.playerPlayFilled, size: 16, color: c, strokeWidth: 0.5)
```

Note: upstream took `height`/`width` separately; `TablerIcon` uses one `size`.

## 4. Remove old plumbing

- Delete `lib/devtools/builders/app_icons_builder.dart`.
- Delete `lib/config/design_system/icons/app_icons.tabler.g.dart` and
  `app_icons.dart` (the generator trigger), update the `icons.dart` barrel.
- Remove the `niibu_creator_app|app_icons_builder` target + `app_icons_builder`
  builder block from `build.yaml`.
- Remove `tabler_icons_next` from creators-app `pubspec.yaml` (now lives inside
  the package as a dev-only generation source).

## 5. Import

Replace the old icon import with:

```dart
import 'package:tabler_icons_pro/tabler_icons_pro.dart';
```

## API mapping

| Old | New |
|-----|-----|
| `AppIcons.home(size: 24)` | `TablerIcon(TablerIcons.home, size: 24)` |
| `AppIcons.user(color: c, strokeWidth: 2)` | `TablerIcon(TablerIcons.user, color: c, strokeWidth: 2)` |
| default `strokeWidth: 1` | default `2` — set `TablerIconTheme(strokeWidth: 1)` |
| `tabler.PlayerPlayFilled(height: h)` | `TablerIcon(TablerIcons.playerPlayFilled, size: h)` |
| (none) | `TablerIcons.home.name / .assetPath / .defaultStrokeWidth` |
