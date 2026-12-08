import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leveling_solo/app/theme/app_layout.dart';

void main() {
  const padding = EdgeInsets.fromLTRB(20, 8, 20, 32);

  group('centred', () {
    test('leaves a phone-width box alone', () {
      const box = BoxConstraints(maxWidth: 412);
      expect(box.centred(padding), padding);
    });

    test('widens both sides equally to cap the content width', () {
      const box = BoxConstraints(maxWidth: 1000);
      final centred = box.centred(padding, 600);
      expect(centred.left, 200);
      expect(centred.right, 200);
      expect(centred.top, padding.top);
      expect(centred.bottom, padding.bottom);
      expect(1000 - centred.horizontal, 600);
    });

    test('leaves an unbounded box alone', () {
      const box = BoxConstraints();
      expect(box.centred(padding), padding);
    });
  });

  test('two columns from a content width of about two phones', () {
    expect(
      const BoxConstraints(maxWidth: 412).fitsTwoColumns(padding),
      isFalse,
    );
    expect(
      const BoxConstraints(maxWidth: 719).fitsTwoColumns(padding),
      isFalse,
    );
    expect(const BoxConstraints(maxWidth: 834).fitsTwoColumns(padding), isTrue);
  });
}
