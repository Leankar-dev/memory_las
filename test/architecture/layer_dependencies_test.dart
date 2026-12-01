import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Falha o build se alguém violar a regra de dependência entre camadas.
class _Rule {
  const _Rule(this.description, this.scope, this.forbidden);

  final String description;
  final String scope; // trecho do caminho que identifica a camada
  final List<String> forbidden; // trechos proibidos em imports
}

const _rules = [
  _Rule('domain é Dart puro', '/domain/', [
    'package:flutter',
    'package:material_ui',
    'package:get_it',
    '/data/',
    '/presentation/',
  ]),
  _Rule('data não conhece UI', '/data/', [
    'package:flutter',
    'package:material_ui',
    '/presentation/',
  ]),
  _Rule('presentation não importa data', '/presentation/', [
    '/data/',
    'package:get_it',
  ]),
  _Rule('core é independente', 'lib/core/', [
    'memory_las/app/',
    'memory_las/features/',
    'memory_las/shared/',
  ]),
  _Rule('shared não conhece features/app', 'lib/shared/', [
    'memory_las/app/',
    'memory_las/features/',
  ]),
  _Rule('features não importam app', 'lib/features/', ['memory_las/app/']),
];

final _featureImport = RegExp(r'memory_las/features/(\w+)/');

Iterable<(String path, List<String> imports)> _dartFiles() sync* {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));
  for (final file in files) {
    final path = file.path.replaceAll(r'\', '/');
    final imports = file
        .readAsLinesSync()
        .where((l) => l.trimLeft().startsWith('import '))
        .toList();
    yield (path, imports);
  }
}

void main() {
  group('Arquitetura em camadas', () {
    for (final rule in _rules) {
      test(rule.description, () {
        final violations = <String>[];
        for (final (path, imports) in _dartFiles()) {
          if (!path.contains(rule.scope)) continue;
          for (final line in imports) {
            if (rule.forbidden.any(line.contains)) {
              violations.add('$path -> $line');
            }
          }
        }
        expect(violations, isEmpty, reason: violations.join('\n'));
      });
    }

    test('features não importam outras features', () {
      final violations = <String>[];
      for (final (path, imports) in _dartFiles()) {
        final own = RegExp(r'lib/features/(\w+)/').firstMatch(path)?.group(1);
        if (own == null) continue;
        for (final line in imports) {
          final other = _featureImport.firstMatch(line)?.group(1);
          if (other != null && other != own) violations.add('$path -> $line');
        }
      }
      expect(violations, isEmpty, reason: violations.join('\n'));
    });
  });
}
