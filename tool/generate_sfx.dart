// Generates the app's sound effects in assets/audio/: short, calm tones
// synthesised from sine and triangle envelopes plus filtered noise, written
// as 16-bit PCM mono WAV at 22050 Hz. Everything is made here, so the
// sounds need no licence.
//
// The output is byte-for-byte deterministic: only basic IEEE arithmetic is
// used (a polynomial sine instead of the platform's, an integer PRNG for
// noise), so CI can check the committed files on any platform.
//
//   dart run tool/generate_sfx.dart          # write
//   dart run tool/generate_sfx.dart --check  # CI: fail if stale
import 'dart:io';
import 'dart:typed_data';

const int sampleRate = 22050;

/// Loudest sample: -6 dBFS.
const double peak = 0.5;

/// Every effect by file name (matches `Sfx.fileName` in the app).
final Map<String, Float64List Function()> sounds = {
  'tap.wav': _tap,
  'quest_done.wav': _questDone,
  'level_up.wav': _levelUp,
  'rank_up.wav': _rankUp,
  'mote.wav': _mote,
  'hop.wav': _hop,
  'splash.wav': _splash,
  'breathe_in.wav': _breatheIn,
  'breathe_out.wav': _breatheOut,
  'boss_hit.wav': _bossHit,
  'purchase.wav': _purchase,
  'lantern_1.wav': () => _lantern(_c5),
  'lantern_2.wav': () => _lantern(_e5),
  'lantern_3.wav': () => _lantern(_g5),
  'lantern_4.wav': () => _lantern(_c6),
};

void main(List<String> args) {
  final check = args.contains('--check');
  final dir = Directory('assets/audio');
  var stale = <String>[];
  if (!check) dir.createSync(recursive: true);
  for (final entry in render().entries) {
    final file = File('${dir.path}/${entry.key}');
    if (check) {
      if (!file.existsSync() || !_same(file.readAsBytesSync(), entry.value)) {
        stale = [...stale, entry.key];
      }
    } else {
      file.writeAsBytesSync(entry.value);
      stdout.writeln('Wrote ${file.path} (${entry.value.length} bytes)');
    }
  }
  if (stale.isNotEmpty) {
    stderr.writeln(
      'Sound effects are out of date: ${stale.join(', ')}. '
      'Run: dart run tool/generate_sfx.dart',
    );
    exitCode = 1;
  }
}

/// Every effect as WAV file bytes, by file name.
Map<String, Uint8List> render() => {
  for (final entry in sounds.entries) entry.key: wav(entry.value()),
};

bool _same(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

// --- The effects ----------------------------------------------------------

// Note frequencies (Hz).
const double _g3 = 196.00;
const double _a3 = 220.00;
const double _c4 = 261.63;
const double _d4 = 293.66;
const double _e4 = 329.63;
const double _g4 = 392.00;
const double _a4 = 440.00;
const double _c5 = 523.25;
const double _e5 = 659.25;
const double _g5 = 783.99;
const double _b5 = 987.77;
const double _c6 = 1046.50;
const double _e6 = 1318.51;
const double _c7 = 2093.00;
const double _g7 = 3135.96;

/// Soft bell: fundamental with quieter, faster-fading overtones.
const List<Partial> _bell = [(1, 1, 1), (2, 0.28, 2), (3, 0.07, 3)];

/// Triangle-like: odd harmonics falling off quickly.
const List<Partial> _triangle = [(1, 1, 1), (3, 0.11, 2), (5, 0.04, 3)];

/// Coin: slightly inharmonic overtones.
const List<Partial> _coin = [(1, 1, 1), (2.76, 0.2, 2), (5.4, 0.05, 3)];

/// A short soft tick for taps.
Float64List _tap() =>
    (Voice(0.07)..pluck(
          0,
          1320,
          0.07,
          1,
          partials: const [(1, 1, 1), (2, 0.2, 2)],
          attack: 0.002,
          curve: 4,
        ))
        .finish();

/// One lantern of Lantern Echo: a single soft bell, long enough to hear
/// while the lantern glows.
Float64List _lantern(double freq) =>
    (Voice(0.7)..pluck(0, freq, 0.7, 0.9, partials: _bell)).finish();

/// A soft two-note chime (E5 → B5).
Float64List _questDone() =>
    (Voice(0.75)
          ..pluck(0, _e5, 0.6, 0.8, partials: _bell)
          ..pluck(0.1, _b5, 0.65, 1, partials: _bell))
        .finish();

/// A rising three-note arpeggio (C5, E5, G5).
Float64List _levelUp() =>
    (Voice(1)
          ..pluck(0, _c5, 0.7, 0.85, partials: _triangle)
          ..pluck(0.11, _e5, 0.72, 0.9, partials: _triangle)
          ..pluck(0.22, _g5, 0.78, 1, partials: _triangle))
        .finish();

/// A soft swell (C major pad) that opens into a chime chord.
Float64List _rankUp() {
  final voice = Voice(2.4);
  for (final (freq, amp) in const [
    (_c4, 0.7),
    (_g4, 0.55),
    (_c5, 0.45),
    (_e5, 0.3),
  ]) {
    voice
      ..pad(0, freq, 2.4, amp, rise: 0.9, hold: 0.5)
      ..pad(0, freq * 1.003, 2.4, amp * 0.6, rise: 0.9, hold: 0.5);
  }
  return (voice
        ..pluck(0.85, _g5, 1.4, 0.45, partials: _bell)
        ..pluck(0.89, _c6, 1.4, 0.4, partials: _bell)
        ..pluck(0.93, _e6, 1.4, 0.35, partials: _bell))
      .finish();
}

/// A tiny high sparkle.
Float64List _mote() =>
    (Voice(0.25)
          ..pluck(
            0,
            _c7,
            0.2,
            1,
            partials: const [(1, 1, 1), (2, 0.15, 2)],
            curve: 4,
          )
          ..pluck(0.05, _g7, 0.18, 0.55, partials: const [(1, 1, 1)], curve: 4))
        .finish();

/// A springy upward blip.
Float64List _hop() =>
    (Voice(0.16)..sweep(0, 320, 640, 0.16, 1, curve: 2, second: 0.2)).finish();

/// Water: low-passed noise that darkens as it fades, plus a small bloop.
Float64List _splash() =>
    (Voice(0.5)
          ..noise(
            0,
            0.5,
            1,
            seed: 7,
            brightFrom: 0.35,
            brightTo: 0.04,
            curve: 2,
          )
          ..sweep(0.02, 620, 300, 0.12, 0.35, curve: 2))
        .finish();

/// Breathing in: a quiet A pad and airy noise swelling up.
Float64List _breatheIn() =>
    (Voice(1.1)
          ..pad(0, _a3, 1.1, 0.8, rise: 0.95, hold: 0, fall: 0.15)
          ..pad(0, _e4, 1.1, 0.5, rise: 0.95, hold: 0, fall: 0.15)
          ..pad(0, _a4, 1.1, 0.2, rise: 0.95, hold: 0, fall: 0.15)
          ..noise(
            0,
            1.1,
            0.25,
            seed: 11,
            brightFrom: 0.03,
            brightTo: 0.09,
            rise: 0.95,
            curve: 0,
          ))
        .finish();

/// Breathing out: a quiet G pad and airy noise settling down.
Float64List _breatheOut() =>
    (Voice(1.1)
          ..pad(0, _g3, 1.1, 0.8, rise: 0.08, hold: 0)
          ..pad(0, _d4, 1.1, 0.5, rise: 0.08, hold: 0)
          ..pad(0, _g4, 1.1, 0.2, rise: 0.08, hold: 0)
          ..noise(
            0,
            1.1,
            0.25,
            seed: 13,
            brightFrom: 0.09,
            brightTo: 0.02,
            rise: 0.08,
            curve: 2,
          ))
        .finish();

/// A low, round thud.
Float64List _bossHit() =>
    (Voice(0.38)
          ..sweep(0, 150, 50, 0.38, 1, curve: 3, second: 0.15)
          ..noise(
            0,
            0.07,
            0.35,
            seed: 3,
            brightFrom: 0.2,
            brightTo: 0.05,
            curve: 2,
          ))
        .finish();

/// A bright coin-like chime (B5 → E6).
Float64List _purchase() =>
    (Voice(0.6)
          ..pluck(0, _b5, 0.25, 0.7, partials: _coin, curve: 4)
          ..pluck(0.07, _e6, 0.53, 1, partials: _coin))
        .finish();

// --- Synthesis ------------------------------------------------------------

/// Frequency ratio, gain and envelope power (higher fades faster).
typedef Partial = (double ratio, double gain, int fade);

/// A mono buffer that effects are mixed into.
class Voice {
  Voice(double seconds) : _data = Float64List(_samples(seconds));

  final Float64List _data;

  static int _samples(double seconds) => (seconds * sampleRate).round();

  /// A struck tone: fast attack, then a smooth `(1 - x)^curve` decay.
  void pluck(
    double start,
    double freq,
    double length,
    double amp, {
    List<Partial> partials = const [(1, 1, 1)],
    double attack = 0.005,
    int curve = 3,
  }) {
    final s0 = _samples(start);
    final n = _samples(length);
    final a = _samples(attack);
    for (var i = 0; i < n && s0 + i < _data.length; i++) {
      final env = i < a ? i / a : _power(1 - (i - a) / (n - a), curve);
      final t = i / sampleRate;
      var value = 0.0;
      for (final (ratio, gain, fade) in partials) {
        value += gain * _power(env, fade) * sinCycles(freq * ratio * t);
      }
      _data[s0 + i] += amp * value;
    }
  }

  /// A held tone: smooth rise over [rise] s, [hold] s at full level, then
  /// a smooth fall to silence (over [fall] s, or the rest of [length]).
  void pad(
    double start,
    double freq,
    double length,
    double amp, {
    required double rise,
    required double hold,
    double? fall,
  }) {
    final s0 = _samples(start);
    final n = _samples(length);
    final r = _samples(rise);
    final h = _samples(hold);
    final f = fall == null ? n - r - h : _samples(fall);
    for (var i = 0; i < n && s0 + i < _data.length; i++) {
      final double env;
      if (i < r) {
        env = _smooth(i / r);
      } else if (i < r + h) {
        env = 1;
      } else {
        final x = (i - r - h) / f;
        env = x >= 1 ? 0 : _smooth(1 - x);
      }
      final t = i / sampleRate;
      _data[s0 + i] += amp * env * sinCycles(freq * t);
    }
  }

  /// A pitch glide from [from] to [to] Hz with a plucked envelope.
  void sweep(
    double start,
    double from,
    double to,
    double length,
    double amp, {
    int curve = 3,
    double second = 0,
  }) {
    final s0 = _samples(start);
    final n = _samples(length);
    final a = _samples(0.004);
    var phase = 0.0;
    for (var i = 0; i < n && s0 + i < _data.length; i++) {
      final x = i / n;
      final freq = from + (to - from) * _smooth(x);
      phase += freq / sampleRate;
      final env = i < a ? i / a : _power(1 - (i - a) / (n - a), curve);
      final value = sinCycles(phase) + second * sinCycles(2 * phase);
      _data[s0 + i] += amp * env * value;
    }
  }

  /// Two-pole low-passed white noise whose brightness (filter coefficient)
  /// moves from [brightFrom] to [brightTo]. With [rise] the level swells
  /// up first; the rest decays with `(1 - x)^curve` (curve 0: holds).
  void noise(
    double start,
    double length,
    double amp, {
    required int seed,
    required double brightFrom,
    required double brightTo,
    double rise = 0.005,
    int curve = 2,
  }) {
    final random = Noise(seed);
    final s0 = _samples(start);
    final n = _samples(length);
    final r = _samples(rise);
    final release = _samples(0.15);
    var low1 = 0.0;
    var low2 = 0.0;
    for (var i = 0; i < n && s0 + i < _data.length; i++) {
      final x = i / n;
      final bright = brightFrom + (brightTo - brightFrom) * x;
      low1 += bright * (random.next() - low1);
      low2 += bright * (low1 - low2);
      double env;
      if (i < r) {
        env = _smooth(i / r);
      } else if (curve == 0) {
        env = 1;
      } else {
        env = _power(1 - (i - r) / (n - r), curve);
      }
      // Never end abruptly.
      if (n - i < release) env *= (n - i) / release;
      // Low-passing takes energy away; bring the level back up.
      _data[s0 + i] += amp * env * low2 * 4;
    }
  }

  /// Normalises to [peak], fades the last few milliseconds out and returns
  /// the samples.
  Float64List finish() {
    var max = 0.0;
    for (final v in _data) {
      final a = v < 0 ? -v : v;
      if (a > max) max = a;
    }
    final gain = max == 0 ? 0.0 : peak / max;
    final tail = _samples(0.008);
    for (var i = 0; i < _data.length; i++) {
      var v = _data[i] * gain;
      final left = _data.length - 1 - i;
      if (left < tail) v *= left / tail;
      _data[i] = v;
    }
    return _data;
  }
}

/// `sin(2π · cycles)` from a Taylor polynomial (error below 1e-7), so the
/// result never depends on the platform's maths library.
double sinCycles(double cycles) {
  var x = cycles - cycles.floorToDouble(); // [0, 1)
  if (x >= 0.5) x -= 1; // [-0.5, 0.5)
  // sin(π - θ) = sin θ: fold into [-0.25, 0.25] cycles.
  if (x > 0.25) {
    x = 0.5 - x;
  } else if (x < -0.25) {
    x = -0.5 - x;
  }
  const twoPi = 6.283185307179586;
  final t = twoPi * x;
  final t2 = t * t;
  return t *
      (1 -
          t2 /
              6 *
              (1 -
                  t2 /
                      20 *
                      (1 -
                          t2 /
                              42 *
                              (1 -
                                  t2 / 72 * (1 - t2 / 110 * (1 - t2 / 156))))));
}

/// Smoothstep on [0, 1].
double _smooth(double x) {
  final c = x < 0 ? 0.0 : (x > 1 ? 1.0 : x);
  return c * c * (3 - 2 * c);
}

double _power(double base, int exponent) {
  final b = base < 0 ? 0.0 : base;
  var result = 1.0;
  for (var i = 0; i < exponent; i++) {
    result *= b;
  }
  return result;
}

/// Deterministic white noise in [-1, 1) (xorshift32).
class Noise {
  Noise(int seed) : _state = seed == 0 ? 1 : seed & 0xFFFFFFFF;

  int _state;

  double next() {
    var x = _state;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _state = x;
    return x / 2147483648.0 - 1;
  }
}

/// 16-bit PCM mono WAV bytes for [samples] in [-1, 1].
Uint8List wav(Float64List samples) {
  const headerSize = 44;
  final dataSize = samples.length * 2;
  final bytes = ByteData(headerSize + dataSize);
  void ascii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      bytes.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  bytes.setUint32(4, 36 + dataSize, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  bytes
    ..setUint32(16, 16, Endian.little) // fmt chunk size
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, sampleRate * 2, Endian.little) // byte rate
    ..setUint16(32, 2, Endian.little) // block align
    ..setUint16(34, 16, Endian.little); // bits per sample
  ascii(36, 'data');
  bytes.setUint32(40, dataSize, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final v = (samples[i] * 32767).round();
    bytes.setInt16(
      headerSize + i * 2,
      v > 32767 ? 32767 : (v < -32768 ? -32768 : v),
      Endian.little,
    );
  }
  return bytes.buffer.asUint8List();
}
