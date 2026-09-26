import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Screens take colours from the theme (`context.tokens`) so Night and Day
/// both work. Fixed colours belong only to the theme itself and to pixel
/// art: sprites, engine scenes and the always-night game screens.
void main() {
  const allowedDirs = [
    'lib/app/theme/',
    'lib/core/game/',
    'lib/features/games/',
    'lib/l10n/gen/',
  ];
  const allowedSegments = ['/art/', '/scene/'];

  bool allowed(String path) =>
      allowedDirs.any(path.startsWith) || allowedSegments.any(path.contains);

  final sources = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .map(
        (f) => (path: f.path.replaceAll(r'\', '/'), text: f.readAsStringSync()),
      )
      .toList();

  test('the legacy AppColors palette is gone', () {
    final users = [
      for (final s in sources)
        if (s.text.contains('AppColors') || s.text.contains('app_colors.dart'))
          s.path,
    ];
    expect(users, isEmpty);
  });

  test('UI code has no hard-coded colours', () {
    final literal = RegExp(r'Color\(0x[0-9A-Fa-f]{8}\)|Color\.fromARGB\(');
    final offenders = [
      for (final s in sources)
        if (!allowed(s.path))
          for (final m in literal.allMatches(s.text))
            '${s.path}:${'\n'.allMatches(s.text.substring(0, m.start)).length + 1}',
    ];
    expect(offenders, isEmpty, reason: 'Use context.tokens instead.');
  });
}
