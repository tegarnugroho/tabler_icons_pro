// Generator for tabler_icons_pro.
//
// Reads SVG templates from the tabler_icons_next package (a dev_dependency) and
// emits strongly-typed const [TablerIconData] entries into
// lib/src/generated/tabler_icons.g.dart.
//
// Only the inner node markup is stored per icon; the `<svg>` wrapper is
// reconstructed at render time (see TablerIconData.svg). The generator fails
// loudly if upstream SVGs drift from the expected structure.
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

/// Default stroke width for generated outline icons.
const double _defaultStrokeWidth = 2.0;

/// Required viewBox for every icon.
const _expectedViewBox = '0 0 24 24';

/// Inner SVG tags we know how to render. Generation fails on anything else.
const _supportedTags = {'path'};

/// Minimum plausible icon count. Guards against a broken/empty upstream.
const _minIconCount = 6000;

/// Converts a PascalCase class name to lowerCamelCase by lowercasing only the
/// first character (so `InfoCircle` -> `infoCircle`, `AB2` -> `aB2`).
String _camel(String pascal) {
  if (pascal.isEmpty) return pascal;
  var name = pascal[0].toLowerCase() + pascal.substring(1);
  if (_keywords.contains(name)) name = '${name}Icon';
  return name;
}

void _fail(String message) {
  stderr.writeln('ERROR: $message');
  exit(1);
}

Future<void> main() async {
  final entry = await Isolate.resolvePackageUri(
    Uri.parse('package:tabler_icons_next/tabler_icons_next.dart'),
  );
  if (entry == null) {
    _fail('tabler_icons_next not resolved. Add it as a dev_dependency '
        'and run `dart pub get`.');
  }
  final srcDir = Directory.fromUri(entry!.resolve('src/'));
  if (!srcDir.existsSync()) _fail('${srcDir.path} not found.');

  final classRe = RegExp(r'class\s+([A-Za-z0-9_]+)\s+extends\s+Icon\s*\{');
  final svgRe = RegExp(r"static const String _svg = '''([\s\S]*?)''';");
  final svgOnlyRe = RegExp(r'<svg[\s\S]*</svg>');
  final categoryRe = RegExp(r'category:\s*"?([^"\n]+?)"?\s*$', multiLine: true);
  // Captures (root attrs, inner markup) from a full <svg> document.
  final svgPartsRe = RegExp(r'<svg([\s\S]*?)>([\s\S]*?)</svg>');
  final viewBoxRe = RegExp(r'viewBox="([^"]*)"');
  final fillRe = RegExp(r'fill="([^"]*)"');
  final tagRe = RegExp(r'<([a-zA-Z]+)');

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
  var filledCount = 0;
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
    var svg = svgOnlyRe.firstMatch(block)?.group(0);
    if (svg == null) _fail('no <svg> found for "$name" (${f.path}).');
    // Upstream outline SVGs embed a `stroke-width="<STROKE_WIDTH>"` placeholder.
    // Its `>` breaks open-tag splitting, and we rebuild the wrapper anyway, so
    // neutralize it before parsing. (Only ever appears in the root attrs.)
    svg = svg!.replaceAll('<STROKE_WIDTH>', '2');

    final parts = svgPartsRe.firstMatch(svg);
    if (parts == null) _fail('malformed <svg> for "$name" (${f.path}).');
    final rootAttrs = parts!.group(1)!;
    final paths = parts.group(2)!.trim();

    // --- Validation: viewBox ---
    final viewBox = viewBoxRe.firstMatch(rootAttrs)?.group(1);
    if (viewBox != _expectedViewBox) {
      _fail('"$name" has viewBox "$viewBox", expected "$_expectedViewBox". '
          'Upstream SVG format changed; review before regenerating.');
    }

    // --- Validation: root variant signature (outline vs filled) ---
    final fill = fillRe.firstMatch(rootAttrs)?.group(1);
    final hasStroke = rootAttrs.contains('stroke=');
    final bool isFilled;
    if (fill == 'currentColor' && !hasStroke) {
      isFilled = true;
    } else if (fill == 'none' && hasStroke) {
      isFilled = false;
    } else {
      _fail('"$name" has unknown root signature '
          '(fill="$fill", stroke=$hasStroke). Only outline (fill=none + '
          'stroke) and filled (fill=currentColor, no stroke) are supported.');
      return;
    }

    // --- Validation: supported inner tags only ---
    for (final m in tagRe.allMatches(paths)) {
      final tag = m.group(1)!;
      if (!_supportedTags.contains(tag)) {
        _fail('"$name" contains unsupported inner tag <$tag>. Supported: '
            '${_supportedTags.join(', ')}. Update _supportedTags and '
            'TablerIconData.svg if this is intended.');
      }
    }

    final category = categoryRe.firstMatch(block)?.group(1)?.trim();

    buf
      ..writeln('  static const TablerIconData $name = TablerIconData(')
      ..writeln("    name: '$name',");
    if (isFilled) buf.writeln('    isFilled: true,');
    if (!isFilled) {
      buf.writeln('    defaultStrokeWidth: $_defaultStrokeWidth,');
    }
    if (category != null && category.isNotEmpty) {
      buf.writeln("    category: '${category.replaceAll("'", r"\'")}',");
    }
    buf
      ..writeln("    paths: r'''$paths''',")
      ..writeln('  );')
      ..writeln();
    count++;
    if (isFilled) filledCount++;
  }
  buf.writeln('}');

  // --- Validation: dataset sanity ---
  if (count < _minIconCount) {
    _fail('only $count icons generated (< $_minIconCount). Upstream parsing '
        'likely broke; aborting to avoid shipping a truncated set.');
  }

  final out = File('lib/src/generated/tabler_icons.g.dart');
  out.writeAsStringSync(buf.toString());
  stdout.writeln('Generated $count icons '
      '(${count - filledCount} outline, $filledCount filled) -> ${out.path}');
}
