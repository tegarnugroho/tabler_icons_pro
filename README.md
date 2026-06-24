# tabler_icons_pro

Strongly-typed [Tabler](https://tabler.io/icons) icons for Flutter, with
**configurable stroke width** — an API that feels like Flutter's `Icon`/`Icons`.

```dart
TablerIcon(TablerIcons.home, size: 24, strokeWidth: 1.5)

TablerIcon(
  TablerIcons.user,
  size: 20,
  strokeWidth: 2,
  color: Colors.blue,
)
```

The icon itself is plain data:

```dart
const icon = TablerIcons.home;
icon.name;               // 'home'
icon.assetPath;          // 'tabler:home'  (logical id)
icon.defaultStrokeWidth; // 2.0
icon.svg(1.5);           // resolved SVG string
```

## Why

Flutter's font-based `Icons` can't vary stroke width. Tabler outline icons are
SVGs with a `stroke-width` attribute, so the weight can match any design system.
This package keeps that flexibility behind a familiar, strongly-typed API.

## How it works

- Each icon is a `const TablerIconData` holding an SVG template with a
  `stroke-width="<STROKE_WIDTH>"` placeholder.
- `TablerIcon` substitutes the resolved stroke width and renders via
  `flutter_svg`'s `SvgPicture.string`, coloring with a `ColorFilter`.
- Icons are **separate `const` symbols**, so unused icons are tree-shaken out of
  your app binary. (No giant asset bundle, no runtime map.)

## Resolution order

Each of `size`, `color`, `strokeWidth` resolves:

`explicit argument` → `TablerIconTheme` → Material `IconTheme` → default.

Set app-wide defaults once:

```dart
TablerIconTheme(
  data: const TablerIconThemeData(strokeWidth: 1.5),
  child: MaterialApp(...),
)
```

## Install

```bash
flutter pub add tabler_icons_pro
```

Or add it to `pubspec.yaml`:

```yaml
dependencies:
  tabler_icons_pro: ^0.1.0
```

<details>
<summary>Local development / contributors</summary>

```yaml
dependencies:
  tabler_icons_pro:
    path: ../tabler_icons_pro        # local checkout
    # git:
    #   url: https://github.com/tegarnugroho/tabler_icons_pro.git
```

</details>

## Regenerating icons (maintainers)

Icons are generated from the `tabler_icons_next` dev-dependency (not shipped at
runtime):

```bash
dart pub get
dart run tool/generate_icons.dart
```

Bump `tabler_icons_next` in `pubspec.yaml` to update the icon set. The default
stroke width is set in `tool/generate_icons.dart` (`_defaultStrokeWidth`).

## License

Code: MIT. Icons: Tabler Icons, MIT © Paweł Kuna.
