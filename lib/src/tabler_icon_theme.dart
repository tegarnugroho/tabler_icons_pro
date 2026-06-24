import 'package:flutter/widgets.dart';

/// Inherited defaults for [TablerIcon], mirroring Flutter's [IconTheme].
@immutable
class TablerIconThemeData {
  const TablerIconThemeData({this.size, this.color, this.strokeWidth});

  final double? size;
  final Color? color;
  final double? strokeWidth;

  TablerIconThemeData copyWith({
    double? size,
    Color? color,
    double? strokeWidth,
  }) =>
      TablerIconThemeData(
        size: size ?? this.size,
        color: color ?? this.color,
        strokeWidth: strokeWidth ?? this.strokeWidth,
      );

  @override
  bool operator ==(Object other) =>
      other is TablerIconThemeData &&
      other.size == size &&
      other.color == color &&
      other.strokeWidth == strokeWidth;

  @override
  int get hashCode => Object.hash(size, color, strokeWidth);
}

/// Establishes default size/color/strokeWidth for descendant [TablerIcon]s.
///
/// ```dart
/// TablerIconTheme(
///   data: const TablerIconThemeData(strokeWidth: 1.5),
///   child: ...,
/// )
/// ```
class TablerIconTheme extends InheritedTheme {
  const TablerIconTheme({super.key, required this.data, required super.child});

  final TablerIconThemeData data;

  static TablerIconThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TablerIconTheme>()?.data ??
      const TablerIconThemeData();

  @override
  bool updateShouldNotify(TablerIconTheme oldWidget) => data != oldWidget.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      TablerIconTheme(data: data, child: child);
}
