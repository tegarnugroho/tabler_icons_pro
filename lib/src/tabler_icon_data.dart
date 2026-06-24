import 'package:flutter/foundation.dart';

/// Immutable descriptor for a single Tabler icon.
///
/// Analogous to Flutter's [IconData], but backed by SVG path data whose stroke
/// width is configurable at render time. Only the inner node markup is stored;
/// the surrounding `<svg>` wrapper is reconstructed by [svg].
@immutable
class TablerIconData {
  const TablerIconData({
    required this.name,
    required this.paths,
    this.isFilled = false,
    this.defaultStrokeWidth = 2.0,
    this.category,
  });

  /// camelCase identifier, e.g. `home`, `userFilled`. Unique and stable; use it
  /// as the serialization key.
  final String name;

  /// Inner SVG node markup (e.g. `<path .../>`), stored verbatim from source.
  final String paths;

  /// Whether this is a filled icon. Filled icons paint with `fill` and ignore
  /// stroke width; outline icons paint with a configurable `stroke-width`.
  ///
  /// Detected from the source SVG (`fill="currentColor"`), not the name.
  final bool isFilled;

  /// Stroke width used when none is supplied by widget or theme. Ignored when
  /// [isFilled] is true.
  final double defaultStrokeWidth;

  /// Tabler category (e.g. `System`, `Math`). May be null.
  final String? category;

  /// Logical identifier. Renamed to [name].
  @Deprecated('Use `name`; this is not a real asset path. Removed in 1.0.0.')
  String get assetPath => name;

  /// Resolved SVG string. [strokeWidth] applies only to outline icons; filled
  /// icons ignore it and fall back to their baked `fill`.
  String svg([double? strokeWidth]) {
    if (isFilled) {
      return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
          'fill="currentColor">$paths</svg>';
    }
    final sw = strokeWidth ?? defaultStrokeWidth;
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
        'fill="none" stroke="currentColor" stroke-width="$sw" '
        'stroke-linecap="round" stroke-linejoin="round">$paths</svg>';
  }

  @override
  bool operator ==(Object other) =>
      other is TablerIconData && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'TablerIconData($name)';
}
