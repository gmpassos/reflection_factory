// Measures the compiled size that reflection adds to an app: native
// (`dart compile exe`), JS (`dart compile js -O2`) and Wasm
// (`dart compile wasm -O2`).
//
// Run with:
//   dart run benchmark/code_size.dart --classes 40
//
// It generates a temporary app with model classes (see [_modelsSource]),
// with and without `@EnableReflection()`, runs `build_runner` on it (with
// this package's builder, through a path dependency), and compiles it to
// each target. With `--markdown` it prints an entry for
// `benchmark/HISTORY.md`. See `benchmark/README.md`.

import 'dart:io';

/// The compile targets: label, then the `dart compile` arguments (the output
/// path is appended).
const _targets = <(String, List<String>)>[
  ('native', ['exe']),
  ('JS', ['js', '-O2']),
  ('Wasm', ['wasm', '-O2']),
];

Future<void> main(List<String> args) async {
  var classes = int.parse(_option(args, 'classes') ?? '40');
  var markdown = args.contains('--markdown');
  var keep = args.contains('--keep');

  if (classes < 2) {
    stderr.writeln(
      '--classes must be at least 2 (the per-class cost is '
      'the slope between 1 and N classes).',
    );
    exit(64);
  }

  var packageRoot = File.fromUri(Platform.script).parent.parent.path;
  var dir = await Directory.systemTemp.createTemp('rf_code_size_');

  try {
    _writePubspec(dir, packageRoot);
    _runOrFail('dart', ['pub', 'get'], dir);

    // Sizes per build: `plain_1`, `reflect_1`, `plain_N`, `reflect_N`.
    var sizes = <String, Map<String, int>>{};
    for (var n in [1, classes]) {
      for (var reflect in [false, true]) {
        var label = '${reflect ? 'reflect' : 'plain'}_$n';
        if (!markdown) stderr.writeln('Building $label ...');
        sizes[label] = _build(dir, n, reflect, label);
      }
    }

    _report(sizes, classes, markdown);
  } finally {
    if (keep) {
      stderr.writeln('Kept: ${dir.path}');
    } else {
      await dir.delete(recursive: true);
    }
  }
}

/// Generates the app with [n] classes ([reflect]: with reflection), runs
/// `build_runner` when needed, and compiles it: the output sizes in bytes,
/// per target label.
Map<String, int> _build(Directory dir, int n, bool reflect, String label) {
  File('${dir.path}/lib/models.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync(_modelsSource(n, reflect));
  File('${dir.path}/bin/main.dart')
    ..createSync(recursive: true)
    ..writeAsStringSync(_mainSource(n, reflect));

  var generated = File('${dir.path}/lib/models.reflection.g.dart');
  if (generated.existsSync()) generated.deleteSync();

  if (reflect) {
    _runOrFail('dart', [
      'run',
      'build_runner',
      'build',
      '--delete-conflicting-outputs',
    ], dir);
  }

  // `dart compile` doesn't create the output directory.
  Directory('${dir.path}/out').createSync(recursive: true);

  var sizes = <String, int>{};
  for (var (target, compileArgs) in _targets) {
    var out = '${dir.path}/out/$label.${compileArgs.first}';
    _runOrFail('dart', [
      'compile',
      ...compileArgs,
      'bin/main.dart',
      '-o',
      out,
    ], dir);
    sizes[target] = File(out).lengthSync();
  }
  return sizes;
}

/// Prints the reflection cost: fixed (`reflect_1 - plain_1`) and per class
/// (the slope from 1 to [classes] classes, minus the plain classes' own).
void _report(Map<String, Map<String, int>> sizes, int classes, bool markdown) {
  int size(String label, String target) => sizes[label]![target]!;

  String kb(num bytes) => '${(bytes / 1024).toStringAsFixed(1)} KB';

  var rows = <List<String>>[];
  for (var (target, _) in _targets) {
    var fixed = size('reflect_1', target) - size('plain_1', target);
    var reflectSlope =
        size('reflect_$classes', target) - size('reflect_1', target);
    var plainSlope = size('plain_$classes', target) - size('plain_1', target);
    var perClass = (reflectSlope - plainSlope) / (classes - 1);
    var total =
        size('reflect_$classes', target) - size('plain_$classes', target);
    rows.add([target, kb(fixed), kb(perClass), kb(total)]);
  }

  var header = [
    'Target',
    'Fixed (runtime)',
    'Per class',
    'Total, $classes classes',
  ];

  if (markdown) {
    var date = DateTime.now().toIso8601String().substring(0, 10);
    print('### $date — ${_gitCommit() ?? '?'}');
    print('');
    print('- **Dart:** ${Platform.version.split(' ').first}');
    print('- **Classes:** $classes');
    print('');
    print('| ${header.join(' | ')} |');
    print('|---|--:|--:|--:|');
    for (var r in rows) {
      print('| ${r.join(' | ')} |');
    }
  } else {
    print('Reflection cost ($classes classes):');
    for (var r in [header, ...rows]) {
      print(r.map((c) => c.padLeft(22)).join());
    }
  }
}

/// The model classes, each with fields of the common JSON types, a getter,
/// two methods and two constructors (and a reference to the previous class).
String _modelsSource(int n, bool reflect) {
  var s = StringBuffer();
  if (reflect) {
    s.writeln("import 'package:reflection_factory/reflection_factory.dart';");
    s.writeln();
    s.writeln("part 'models.reflection.g.dart';");
    s.writeln();
    s.writeln('@EnableReflection()');
  }
  s.writeln('enum Status { active, inactive, banned }');
  s.writeln();

  for (var i = 0; i < n; i++) {
    var parent = i > 0 ? 'Model${i - 1}' : null;
    if (reflect) s.writeln('@EnableReflection()');
    s.writeln('class Model$i {');
    s.writeln('  String name;');
    s.writeln('  int count;');
    s.writeln('  double? score;');
    s.writeln('  DateTime? created;');
    s.writeln('  List<String> tags;');
    s.writeln('  Status status;');
    if (parent != null) s.writeln('  $parent? parent;');
    s.writeln();
    s.writeln(
      '  Model$i({required this.name, this.count = 0, this.score, '
      'this.created, this.tags = const [], this.status = Status.active'
      '${parent != null ? ', this.parent' : ''}});',
    );
    s.writeln();
    s.writeln("  Model$i.empty() : this(name: '');");
    s.writeln();
    s.writeln('  bool get hasTags => tags.isNotEmpty;');
    s.writeln();
    s.writeln(r"  String describe(String prefix) => '$prefix:$name:$count';");
    s.writeln();
    s.writeln('  int add(int a, int b) => a + b + count;');
    s.writeln('}');
    s.writeln();
  }
  return s.toString();
}

/// Uses every class: with reflection, decodes, encodes, reads a field and
/// invokes a method of each through it; without, does the same directly.
String _mainSource(int n, bool reflect) {
  var s = StringBuffer();
  s.writeln("import 'package:code_size_app/models.dart';");
  if (reflect) {
    s.writeln("import 'package:reflection_factory/reflection_factory.dart';");
  }
  s.writeln();
  s.writeln('void main() {');
  s.writeln(
    "  var json = <String, Object?>{'name': 'a', 'count': 2, "
    "'score': 1.5, 'created': '2020-01-02', 'tags': ['x'], "
    "'status': 'inactive'};",
  );
  if (reflect) {
    s.writeln('  var reflections = <ClassReflection>[');
    for (var i = 0; i < n; i++) {
      s.writeln('    Model$i\$reflection(),');
    }
    s.writeln('  ];');
    s.writeln('  for (var r in reflections) {');
    s.writeln('    var o = r.fromJson(json);');
    s.writeln('    var ro = r.withObject(o);');
    s.writeln('    print(ro.toJsonEncoded());');
    s.writeln("    print(ro.getField('name'));");
    s.writeln("    print(ro.invokeMethod('describe', ['p']));");
    s.writeln('  }');
  } else {
    for (var i = 0; i < n; i++) {
      s.writeln(
        "  var o$i = Model$i(name: json['name'] as String, "
        "count: json['count'] as int);",
      );
      s.writeln(
        "  print('\${o$i.name} \${o$i.describe('p')} "
        "\${o$i.add(1, 2)} \${o$i.hasTags}');",
      );
    }
  }
  s.writeln('}');
  return s.toString();
}

void _writePubspec(Directory dir, String packageRoot) {
  File('${dir.path}/pubspec.yaml').writeAsStringSync('''
name: code_size_app
publish_to: none

environment:
  sdk: '>=3.14.0 <4.0.0'

dependencies:
  reflection_factory:
    path: $packageRoot

dev_dependencies:
  build_runner: any
''');
}

/// Runs [executable] in [dir], exiting with its output if it fails.
void _runOrFail(String executable, List<String> args, Directory dir) {
  var r = Process.runSync(executable, args, workingDirectory: dir.path);
  if (r.exitCode != 0) {
    stderr.writeln('Failed: $executable ${args.join(' ')}');
    stderr.writeln(r.stdout);
    stderr.writeln(r.stderr);
    exit(1);
  }
}

String? _option(List<String> args, String name) {
  var prefix = '--$name';
  for (var i = 0; i < args.length; i++) {
    var a = args[i];
    if (a == prefix && i + 1 < args.length) return args[i + 1];
    if (a.startsWith('$prefix=')) return a.substring(prefix.length + 1);
  }
  return null;
}

/// The current commit, `(modified)` when the working tree has changes.
String? _gitCommit() {
  var r = Process.runSync('git', ['rev-parse', '--short', 'HEAD']);
  if (r.exitCode != 0) return null;
  var commit = (r.stdout as String).trim();
  var status = Process.runSync('git', ['status', '--porcelain']);
  var modified =
      status.exitCode == 0 && (status.stdout as String).trim().isNotEmpty;
  return modified ? '$commit (modified)' : commit;
}
