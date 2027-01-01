import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Senior QA Audit: Architectural Invariants & Guardrails (AGENTS.md)', () {
    final Directory libDir = Directory('lib');
    final List<File> dartFiles = libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((File f) => f.path.endsWith('.dart'))
        .toList();

    test('Guardrail 1: 100% Offline-First - No telemetry or remote cloud SDK imports', () {
      final List<String> forbiddenPackages = <String>[
        'firebase',
        'supabase',
        'sentry',
        'google_analytics',
        'crashlytics',
      ];

      final List<String> violations = <String>[];

      for (final File file in dartFiles) {
        final List<String> lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i++) {
          final String line = lines[i];
          if (line.trim().startsWith('import ') || line.trim().startsWith('export ')) {
            for (final String forbidden in forbiddenPackages) {
              if (line.toLowerCase().contains(forbidden)) {
                violations.add('${file.path}:${i + 1} -> $line');
              }
            }
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Forbidden cloud/telemetry package imports found in lib/:\n${violations.join('\n')}',
      );
    });

    test('Guardrail 1b: los clientes HTTP solo existen en la puerta de red', () {
      final List<String> violations = <String>[];

      for (final File file in dartFiles) {
        // Las actualizaciones, los precios y el enlace con el PC viven en lib/core/network/.
        if (file.path.replaceAll(r'\', '/').contains('lib/core/network/')) {
          continue;
        }

        final List<String> lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i++) {
          final String line = lines[i].trim();
          if (line.startsWith('import ') &&
              (line.contains('package:http/') || line.contains('package:dio/'))) {
            violations.add('${file.path}:${i + 1} -> $line');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Unauthorized HTTP client imports outside lib/core/network/:\n${violations.join('\n')}',
      );
    });

    test('Guardrail 1c: el actualizador solo habla con GitHub', () {
      final String source = File('lib/core/network/update_service.dart').readAsStringSync();
      final Iterable<String> hosts = RegExp(r'https://([a-z0-9.-]+)')
          .allMatches(source)
          .map((RegExpMatch m) => m.group(1)!);
      expect(hosts, isNotEmpty);
      expect(
        hosts.every((String h) => h == 'github.com' || h == 'api.github.com'),
        isTrue,
        reason: 'Hosts: ${hosts.toSet()}',
      );
    });

    test('Guardrail 2: Zero Placeholders - No TODO, FIXME, or truncated code comments in lib/', () {
      final RegExp placeholderRegex = RegExp(r'\b(TODO|FIXME|HACK)\b', caseSensitive: true);
      final List<String> violations = <String>[];

      for (final File file in dartFiles) {
        final List<String> lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i++) {
          final String line = lines[i];
          if (placeholderRegex.hasMatch(line)) {
            violations.add('${file.path}:${i + 1} -> $line');
          }
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'Found TODO/FIXME/HACK placeholders in production codebase:\n${violations.join('\n')}',
      );
    });

    test('ni micrófono ni almacenamiento: los que trae la cámara se retiran', () {
      final String manifiesto = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      for (final String p in <String>[
        'RECORD_AUDIO',
        'WRITE_EXTERNAL_STORAGE',
        'READ_EXTERNAL_STORAGE',
      ]) {
        expect(manifiesto, contains('android.permission.$p" tools:node="remove"'));
      }
    });

    test('Guardrail 4: Android allowBackup="false" enforced in AndroidManifest.xml', () {
      final File manifestFile = File('android/app/src/main/AndroidManifest.xml');
      expect(manifestFile.existsSync(), isTrue, reason: 'AndroidManifest.xml must exist');

      final String content = manifestFile.readAsStringSync();
      expect(
        content.contains('android:allowBackup="false"'),
        isTrue,
        reason: 'AndroidManifest.xml must explicitly contain android:allowBackup="false" to prevent data leaks',
      );
    });

    test('Guardrail 3: Zero untyped dynamic in core DAOs and Mathematical Utilities', () {
      final Directory coreDir = Directory('lib/core');
      final Directory sharedDir = Directory('lib/shared');
      final List<File> sensitiveFiles = <File>[
        ...coreDir.listSync(recursive: true).whereType<File>(),
        ...sharedDir.listSync(recursive: true).whereType<File>(),
      ].where((File f) => f.path.endsWith('.dart') && !f.path.contains('.g.dart')).toList();

      final RegExp dynamicParamOrReturn = RegExp(r'\b(dynamic)\s+[a-zA-Z0-9_]+\s*(\(|=>|\{|=)');
      final List<String> warnings = <String>[];

      for (final File file in sensitiveFiles) {
        final List<String> lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i++) {
          final String line = lines[i];
          if (line.trim().startsWith('//')) continue;
          if (dynamicParamOrReturn.hasMatch(line)) {
            warnings.add('${file.path}:${i + 1} -> $line');
          }
        }
      }

      expect(
        warnings,
        isEmpty,
        reason:
            'Found explicit untyped "dynamic" declarations in core/shared logic:\n${warnings.join('\n')}',
      );
    });

    test('Guardrail 7: La hora actual solo se obtiene a través de core/clock', () {
      const Set<String> allowed = <String>{
        'lib/core/clock/clock.dart',
        'lib/core/dominio/fechas.dart',
      };
      final List<String> violations = <String>[];
      for (final File file in dartFiles) {
        final String path = file.path.replaceAll(r'\\', '/');
        if (allowed.contains(path) || path.endsWith('.g.dart')) continue;
        final List<String> lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i++) {
          final String line = lines[i].trim();
          if (line.startsWith('//')) continue;
          if (line.contains('DateTime.now()')) violations.add('$path:${i + 1} -> $line');
        }
      }
      expect(
        violations,
        isEmpty,
        reason: 'Usa clockProvider / Clock en lugar de DateTime.now():\n${violations.join('\n')}',
      );
    });

    test('Guardrail 8: la interfaz no escribe SQL ni toca las tablas: usa el dominio', () {
      const List<String> prohibido = <String>[
        '.customStatement(',
        '.customUpdate(',
        '.customInsert(',
        '.into(',
      ];
      final List<String> violations = <String>[];
      for (final File file in dartFiles) {
        final String path = file.path.replaceAll(r'\\', '/');
        if (!path.contains('/presentation/') && !path.startsWith('lib/shared/')) continue;
        final List<String> lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i++) {
          if (prohibido.any(lines[i].contains)) violations.add('$path:${i + 1} -> ${lines[i]}');
        }
      }
      expect(violations, isEmpty, reason: violations.join('\n'));
    });

    test('Guardrail 11: el dinero son enteros; ningún monto se guarda en coma flotante', () {
      final String tablas = File('lib/core/database/tablas.drift').readAsStringSync();
      expect(RegExp('"[a-z_]*(_minor|_bp|_e8)" REAL').allMatches(tablas), isEmpty);
    });

    test('Guardrail 9: core/ y shared/ no dependen de features/', () {
      final List<String> violations = <String>[];
      for (final File file in dartFiles) {
        final String path = file.path.replaceAll(r'\\', '/');
        if (!path.startsWith('lib/core/') && !path.startsWith('lib/shared/')) continue;
        if (path.endsWith('.g.dart')) continue;
        final List<String> lines = file.readAsLinesSync();
        for (int i = 0; i < lines.length; i++) {
          final String line = lines[i].trim();
          if (line.startsWith('import ') && line.contains('features/')) {
            violations.add('$path:${i + 1} -> $line');
          }
        }
      }
      expect(violations, isEmpty, reason: violations.join('\n'));
    });
  });
}
