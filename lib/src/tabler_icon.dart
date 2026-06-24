import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'tabler_icon_data.dart';
import 'tabler_icon_theme.dart';

/// Renders a [TablerIconData] with configurable size, color and stroke width.
///
/// Feels like Flutter's [Icon]:
///
/// ```dart
/// TablerIcon(TablerIcons.home, size: 24, strokeWidth: 1.5)
/// ```
///
/// Resolution order for each property:
/// explicit argument -> [TablerIconTheme] -> Material [IconTheme] -> default.
class TablerIcon extends StatelessWidget {
  const TablerIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
    this.semanticLabel,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.matchTextDirection = false,
  });

  final TablerIconData icon;
  final double? size;
  final Color? color;
  final double? strokeWidth;
  final String? semanticLabel;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final bool matchTextDirection;

  @override
  Widget build(BuildContext context) {
    final tabler = TablerIconTheme.of(context);
    final material = IconTheme.of(context);

    final resolvedSize = size ?? tabler.size ?? material.size ?? 24.0;
    final resolvedColor =
        color ?? tabler.color ?? material.color ?? const Color(0xFF000000);
    final resolvedStroke =
        strokeWidth ?? tabler.strokeWidth ?? icon.defaultStrokeWidth;

    return SvgPicture.string(
      icon.svg(resolvedStroke),
      width: resolvedSize,
      height: resolvedSize,
      fit: fit,
      alignment: alignment,
      matchTextDirection: matchTextDirection,
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
