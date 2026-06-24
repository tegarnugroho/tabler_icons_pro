import 'package:flutter/foundation.dart';

/// Immutable descriptor for a single Tabler icon.
///
/// Analogous to Flutter's [IconData], but backed by an SVG template whose
/// stroke width is configurable at render time.
@immutable
class TablerIconData {
  const TablerIconData({
    required this.name,
    required String svgTemplate,
    this.defaultStrokeWidth = 2.0,
    this.category,
  }) : _svgTemplate = svgTemplate;

  /// camelCase identifier, e.g. `home`, `userFilled`.
  final String name;

  /// Stroke width used when none is supplied by widget or theme.
  final double defaultStrokeWidth;

  /// Tabler category (e.g. `System`, `Math`). May be null.
  final String? category;

  /// SVG source with a `<STROKE_WIDTH>` placeholder.
  final String _svgTemplate;

  /// Logical identifier. Not a real bundled file (SVG is embedded).
  String get assetPath => 'tabler:$name';

  /// Whether this icon is a filled variant (stroke width has no effect).
  bool get isFilled => name.endsWith('Filled');

  /// Raw template, placeholder intact. Exposed for advanced use.
  String get template => _svgTemplate;

  /// Resolved SVG string for [strokeWidth] (falls back to [defaultStrokeWidth]).
  String svg([double? strokeWidth]) => _svgTemplate.replaceAll(
        '<STROKE_WIDTH>',
        (strokeWidth ?? defaultStrokeWidth).toString(),
      );

  @override
  bool operator ==(Object other) =>
      other is TablerIconData && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'TablerIconData($name)';
}
