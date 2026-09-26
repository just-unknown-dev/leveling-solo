import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_storage/just_storage.dart';
import 'package:leveling_solo/core/data/storage/kv_location_io.dart';

void main() {
  late Directory base;

  setUp(() => base = Directory.systemTemp.createTempSync('kv_test_'));
  tearDown(() => base.deleteSync(recursive: true));

  test('first open copies the old default store, then keeps its own', () async {
    final legacy = await JustStorage.standard(base);
    await legacy.write('finance.currency.code', 'INR');
    await legacy.write('finance.currency.code#t', '2026-09-20T10:00:00.000Z');

    final store = await openKvStorage(base: base);
    expect(await store.read('finance.currency.code'), 'INR');
    expect(
      await store.read('finance.currency.code#t'),
      '2026-09-20T10:00:00.000Z',
    );
    expect(
      File('${base.path}/$kvFolderName/just_storage.json').existsSync(),
      isTrue,
    );
  });

  test('writes to the shared default store no longer reach ours', () async {
    final store = await openKvStorage(base: base);
    await store.write('ui.theme_mode', 'night');

    // Another library (the game engine's cache) using the default folder.
    final other = await JustStorage.standard(base);
    await other.write('jge.cache', 'x');

    final reopened = await openKvStorage(base: base);
    expect(await reopened.read('ui.theme_mode'), 'night');
    expect(await reopened.read('jge.cache'), isNull);
  });

  test('the copy happens only once', () async {
    final legacy = await JustStorage.standard(base);
    await legacy.write('pip.name', 'Pip');
    final store = await openKvStorage(base: base);
    await store.write('pip.name', 'Sprout');

    await legacy.write('pip.name', 'Old');
    final again = await openKvStorage(base: base);
    expect(await again.read('pip.name'), 'Sprout');
  });
}
