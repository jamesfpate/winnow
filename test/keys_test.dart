import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:winnow/keys.dart';

void main() {
  test('digits switch mode until ratings and labels take them', () {
    final off = defaultKeys();
    expect(off['app.single'], contains(LogicalKeyboardKey.digit1.keyId));
    expect(off['review.rate1'], isEmpty);
    expect(off['review.labelRed'], isEmpty);
    final on = defaultKeys(ratings: true, labels: true);
    expect(on['app.single'], isNot(contains(LogicalKeyboardKey.digit1.keyId)));
    expect(on['app.single'], contains(LogicalKeyboardKey.keyI.keyId));
    expect(on['review.rate5'], [LogicalKeyboardKey.digit5.keyId]);
    expect(on['grid.labelBlue'], [LogicalKeyboardKey.digit9.keyId]);
    expect(on['grid.labelPurple'], isEmpty);
  });

  test('no two actions on one screen share a default key', () {
    for (final opts in [(false, false), (true, true)]) {
      final keys = defaultKeys(ratings: opts.$1, labels: opts.$2);
      for (final screen in ['review', 'grid', 'full']) {
        final seen = <int, String>{};
        for (final a in keyActions.where((a) => a.screen == screen || a.screen == 'app')) {
          for (final k in keys[a.id]!) {
            expect(seen[k], isNull, reason: '${a.id} and ${seen[k]} share ${keyName(k)}');
            seen[k] = a.id;
          }
        }
      }
    }
  });
}
