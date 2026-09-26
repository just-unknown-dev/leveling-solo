import 'dart:math';

import '../time/clock.dart';

/// Generates RFC 9562 UUID version 7 strings.
///
/// v7 ids start with a millisecond timestamp, so sorting them as strings sorts
/// records by creation time. Ids created in the same millisecond stay ordered
/// thanks to a 12-bit counter.
class UuidV7 {
  UuidV7({Clock clock = const SystemClock(), Random? random})
    : _clock = clock,
      _random = random ?? Random.secure();

  final Clock _clock;
  final Random _random;

  int _lastMs = -1;
  int _sequence = 0;

  String next() {
    var ms = _clock.now().millisecondsSinceEpoch;
    if (ms <= _lastMs) {
      // Same (or rewound) millisecond: keep ids strictly increasing.
      ms = _lastMs;
      _sequence++;
      if (_sequence > 0xFFF) {
        ms++;
        _sequence = _random.nextInt(0x400);
      }
    } else {
      _sequence = _random.nextInt(0x400);
    }
    _lastMs = ms;

    final bytes = List<int>.filled(16, 0);
    // Division instead of shifts: on the web, bitwise operators truncate to
    // 32 bits, but the timestamp needs 48.
    var rest = ms;
    for (var i = 5; i >= 0; i--) {
      bytes[i] = rest % 256;
      rest ~/= 256;
    }
    bytes[6] = 0x70 | ((_sequence >> 8) & 0x0F); // version 7
    bytes[7] = _sequence & 0xFF;
    bytes[8] = 0x80 | _random.nextInt(0x40); // RFC 4122 variant
    for (var i = 9; i < 16; i++) {
      bytes[i] = _random.nextInt(256);
    }

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  static final RegExp _pattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  static bool isValid(String value) => _pattern.hasMatch(value);
}
