import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabler_icons_pro/tabler_icons_pro.dart';

void main() {
  group('TablerIconData', () {
    test('exposes metadata', () {
      const icon = TablerIcons.home;
      expect(icon.name, 'home');
      expect(icon.assetPath, 'tabler:home');
      expect(icon.defaultStrokeWidth, 2.0);
    });

    test('svg() substitutes stroke width', () {
      const icon = TablerIcons.home;
      expect(icon.template, contains('<STROKE_WIDTH>'));
      final out = icon.svg(1.5);
      expect(out, contains('stroke-width="1.5"'));
      expect(out, isNot(contains('<STROKE_WIDTH>')));
    });

    test('svg() falls back to defaultStrokeWidth', () {
      const icon = TablerIcons.user;
      expect(icon.svg(), contains('stroke-width="2.0"'));
    });

    test('equality by name', () {
      expect(TablerIcons.home, equals(TablerIcons.home));
      expect(TablerIcons.home, isNot(equals(TablerIcons.user)));
    });
  });

  group('TablerIcon widget', () {
    testWidgets('renders without error', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: TablerIcon(TablerIcons.home, size: 24, strokeWidth: 1.5),
        ),
      );
      expect(find.byType(TablerIcon), findsOneWidget);
    });

    testWidgets('inherits strokeWidth from TablerIconTheme', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: TablerIconTheme(
            data: TablerIconThemeData(strokeWidth: 1.0),
            child: TablerIcon(TablerIcons.user),
          ),
        ),
      );
      final widget = tester.widget<TablerIcon>(find.byType(TablerIcon));
      expect(widget.strokeWidth, isNull); // resolved at build via theme
      expect(TablerIconTheme.of(tester.element(find.byType(TablerIcon)))
          .strokeWidth, 1.0);
    });
  });
}
