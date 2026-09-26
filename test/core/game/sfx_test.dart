import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/core/data/storage/kv_service.dart';
import 'package:leveling_solo/core/game/game_host.dart';
import 'package:leveling_solo/core/game/haptics_service.dart';
import 'package:leveling_solo/core/game/sfx_service.dart';
import 'package:leveling_solo/core/settings/app_settings.dart';

import '../../../tool/generate_sfx.dart' as generator;

/// Samples of a 16-bit mono WAV file (after its 44-byte header).
Int16List _samples(Uint8List wav) => Int16List.sublistView(wav, 44);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('sound files', () {
    test('every effect has a generated file', () {
      for (final sfx in Sfx.values) {
        expect(generator.sounds.keys, contains(sfx.fileName));
        expect(File(sfx.assetKey).existsSync(), isTrue, reason: sfx.assetKey);
      }
      expect(generator.sounds, hasLength(Sfx.values.length));
    });

    test('the committed files match the generator', () {
      for (final entry in generator.render().entries) {
        final committed = File('assets/audio/${entry.key}').readAsBytesSync();
        expect(committed, entry.value, reason: '${entry.key} is stale');
      }
    });

    test('effects are short, mono 22 kHz and peak at -6 dBFS', () {
      for (final entry in generator.render().entries) {
        final wav = entry.value;
        final header = ByteData.sublistView(wav);
        expect(header.getUint16(22, Endian.little), 1, reason: 'mono');
        expect(header.getUint32(24, Endian.little), 22050);
        expect(header.getUint16(34, Endian.little), 16);
        final samples = _samples(wav);
        final seconds = samples.length / 22050;
        final limit = entry.key == 'rank_up.wav' ? 2.5 : 1.2;
        expect(seconds, lessThanOrEqualTo(limit), reason: entry.key);
        final peak = samples.fold<int>(0, (m, s) => s.abs() > m ? s.abs() : m);
        expect(peak, inInclusiveRange(16000, 16384), reason: entry.key);
        // Fades out: no click at the end.
        expect(samples.last, 0, reason: entry.key);
      }
    });

    test('the polynomial sine is accurate', () {
      for (var i = 0; i <= 400; i++) {
        final cycles = i / 97 - 2;
        expect(
          generator.sinCycles(cycles),
          closeTo(_sin(cycles), 1e-6),
          reason: '$cycles',
        );
      }
    });
  });

  group('SfxService', () {
    test(
      'stays silent without settings, with sound off or no engine',
      () async {
        final settings = AppSettings(KvService(MemoryKvBackend()));
        final host = GameHost(enabled: false);
        final sfx = SfxService(settings: settings)..attachHost(host);
        expect(sfx.enabled, isFalse);
        await sfx.play(Sfx.tap);

        await settings.setSound(true);
        expect(sfx.enabled, isTrue);
        // The engine is off in tests: nothing plays, nothing throws.
        await sfx.play(Sfx.levelUp);
        await sfx.preload();
        expect(host.status.value, GameHostStatus.disabled);

        expect(SfxService().enabled, isFalse);
        sfx.dispose();
      },
    );

    test('maps effects to their files', () {
      expect(Sfx.questDone.fileName, 'quest_done.wav');
      expect(Sfx.breatheOut.enginePath, 'audio/breathe_out.wav');
      expect(Sfx.bossHit.assetKey, 'assets/audio/boss_hit.wav');
    });
  });

  group('HapticsService', () {
    test('follows the haptics setting', () async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              calls.add(call.arguments as String);
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      final settings = AppSettings(KvService(MemoryKvBackend()));
      await settings.load();
      final haptics = HapticsService(settings: settings);
      haptics
        ..selection()
        ..heavy();
      await Future<void>.delayed(Duration.zero);
      expect(calls, [
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.heavyImpact',
      ]);

      await settings.setHaptics(false);
      haptics.medium();
      HapticsService().light();
      await Future<void>.delayed(Duration.zero);
      expect(calls, hasLength(2));
    });
  });
}

/// Reference sine via a long Taylor series around the nearest multiple of
/// 2π (keeps the test free of platform maths too).
double _sin(double cycles) {
  const twoPi = 6.283185307179586;
  final x = (cycles - cycles.roundToDouble()) * twoPi;
  var term = x;
  var sum = x;
  for (var n = 1; n < 20; n++) {
    term *= -x * x / ((2 * n) * (2 * n + 1));
    sum += term;
  }
  return sum;
}
