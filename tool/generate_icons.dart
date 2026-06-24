// Generator for tabler_icons_pro.
//
// Reads SVG templates from the tabler_icons_next package (a dev_dependency) and
// emits strongly-typed const [TablerIconData] entries into
// lib/src/generated/tabler_icons.g.dart.
//
// Run from the package root:
//   dart pub get
//   dart run tool/generate_icons.dart
import 'dart:io';
import 'dart:isolate';

/// Dart reserved words. Colliding icon names get an `Icon` suffix.
const _keywords = {
  'abstract', 'as', 'assert', 'async', 'await', 'base', 'break', 'case',
  'catch', 'class', 'const', 'continue', 'covariant', 'default', 'deferred',
  'do', 'dynamic', 'else', 'enum', 'export', 'extends', 'extension', 'external',
  'factory', 'false', 'final', 'finally', 'for', 'function', 'get', 'hide',
  'if', 'implements', 'import', 'in', 'interface', 'is', 'late', 'library',
  'mixin', 'new', 'null', 'of', 'on', 'operator', 'part', 'required',
  'rethrow', 'return', 'sealed', 'set', 'show', 'static', 'super', 'switch',
  'sync', 'this', 'throw', 'true', 'try', 'typedef', 'var', 'void', 'when',
  'while', 'with', 'yield',
};

/// Default stroke width for generated icons.
/// Set to 1.0 if you want parity with the old creators-app `AppIcons` default.
const double _defaultStrokeWidth = 2.0;

/// Converts a PascalCase class name to lowerCamelCase by lowercasing only the
/// first character (so `InfoCircle` -> `infoCircle`, `AB2` -> `aB2`). This
/// matches the original creators-app generator, keeping migration mechanical.
String _camel(String pascal) {
  if (pascal.isEmpty) return pascal;
  var name = pascal[0].toLowerCase() + pascal.substring(1);
  if (_keywords.contains(name)) name = '${name}Icon';
  return name;
}

Future<void> main() async {
  final entry = await Isolate.resolvePackageUri(
    Uri.parse('package:tabler_icons_next/tabler_icons_next.dart'),
  );
  if (entry == null) {
    stderr.writeln(
        'ERROR: tabler_icons_next not resolved. Add it as a dev_dependency '
        'and run `dart pub get`.');
    exit(1);
  }
  final srcDir = Directory.fromUri(entry.resolve('src/'));
  if (!srcDir.existsSync()) {
    stderr.writeln('ERROR: ${srcDir.path} not found.');
    exit(1);
  }

  final classRe = RegExp(r'class\s+([A-Za-z0-9_]+)\s+extends\s+Icon\s*\{');
  final svgRe = RegExp(r"static const String _svg = '''([\s\S]*?)''';");
  final svgOnlyRe = RegExp(r'<svg[\s\S]*</svg>');
  final categoryRe = RegExp(r'category:\s*"?([^"\n]+?)"?\s*$', multiLine: true);

  final files = srcDir
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.contains('internal'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  final buf = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln('// Source: tabler_icons_next. '
        'Regenerate: dart run tool/generate_icons.dart')
    ..writeln("import '../tabler_icon_data.dart';")
    ..writeln()
    ..writeln('abstract final class TablerIcons {')
    ..writeln('  const TablerIcons._();')
    ..writeln();

  var count = 0;
  final seen = <String>{};
  for (final f in files) {
    final content = f.readAsStringSync();
    final cls = classRe.firstMatch(content);
    final raw = svgRe.firstMatch(content);
    if (cls == null || raw == null) continue;

    final name = _camel(cls.group(1)!);
    if (!seen.add(name)) {
      stderr.writeln('WARN: duplicate name "$name" skipped (${f.path}).');
      continue;
    }
    final block = raw.group(1)!;
    final svg = svgOnlyRe.firstMatch(block)?.group(0) ?? block;
    final category = categoryRe.firstMatch(block)?.group(1)?.trim();

    buf
      ..writeln('  static const TablerIconData $name = TablerIconData(')
      ..writeln("    name: '$name',")
      ..writeln('    defaultStrokeWidth: $_defaultStrokeWidth,');
    if (category != null && category.isNotEmpty) {
      buf.writeln("    category: '${category.replaceAll("'", r"\'")}',");
    }
    buf
      ..writeln("    svgTemplate: r'''$svg''',")
      ..writeln('  );')
      ..writeln();
    count++;
  }
  buf.writeln('}');

  final out = File('lib/src/generated/tabler_icons.g.dart');
  out.writeAsStringSync(buf.toString());
  stdout.writeln('Generated $count icons -> ${out.path}');
}
