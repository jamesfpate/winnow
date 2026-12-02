import 'package:flutter_test/flutter_test.dart';
import 'package:winnow/filter.dart';
import 'package:winnow/info.dart';
import 'package:winnow/models.dart';

Item photo(String path, {int w = 4000, int h = 3000, DateTime? at, List<String> extras = const []}) =>
    Item.file(path, taken: (at ?? DateTime(2026, 7, 12, 10)).millisecondsSinceEpoch, bucket: 'Camera', width: w, height: h, extras: extras);

void main() {
  final a = photo('/x/IMG_1.JPG', extras: ['/x/IMG_1.CR2']);
  final b = photo('/x/IMG_2.JPG', w: 3000, h: 4000, at: DateTime(2026, 7, 14, 9));
  final v = Item.file('/x/clip.mp4', taken: DateTime(2026, 7, 12).millisecondsSinceEpoch, bucket: 'Camera', duration: 45);
  setUp(() {
    photoNotes = {a.id: 'First walk in the park'};
    photoRatings = {a.id: 4, b.id: 2};
    photoKeywords = {a.id: ['dog', 'Park']};
    photoLabels = {b.id: 'Red'};
  });

  bool m(FilterRule r, Item i) => r.matches(i, album: (i) => i == a ? '2026-07 Hawaii' : '');

  test('text rules', () {
    expect(m(FilterRule('description', 'contains', 'walk'), a), isTrue);
    expect(m(FilterRule('description', 'empty'), b), isTrue);
    expect(m(FilterRule('text', 'contains', 'hawaii'), a), isTrue);
    expect(m(FilterRule('name', 'starts', 'img_2'), b), isTrue);
    expect(m(FilterRule('album', 'not', 'hawaii'), b), isTrue);
  });

  test('keywords, choices, numbers and dates', () {
    expect(m(FilterRule('keyword', 'has', 'park'), a), isTrue);
    expect(m(FilterRule('keyword', 'none'), b), isTrue);
    expect(m(FilterRule('type', 'is', 'video'), v), isTrue);
    expect(m(FilterRule('label', 'is', ''), a), isTrue);
    expect(m(FilterRule('raw', 'is', 'yes'), a), isTrue);
    expect(m(FilterRule('shape', 'is', 'portrait'), b), isTrue);
    expect(m(FilterRule('rating', 'min', '4'), a), isTrue);
    expect(m(FilterRule('rating', 'min', '4'), b), isFalse);
    expect(m(FilterRule('rating', 'eq', '0'), v), isTrue);
    expect(m(FilterRule('mp', 'between', '10', '13'), a), isTrue);
    expect(m(FilterRule('length', 'min', '30'), v), isTrue);
    final day = DateTime(2026, 7, 12).millisecondsSinceEpoch.toString();
    expect(m(FilterRule('date', 'on', day), a), isTrue);
    expect(m(FilterRule('date', 'after', day), b), isTrue);
    expect(m(FilterRule('date', 'before', day), a), isFalse);
  });

  test('all or any, and unfinished rules are left out', () {
    final f = PhotoFilter(rules: [FilterRule('rating', 'min', '4'), FilterRule('label', 'is', 'Red'), FilterRule('description', 'contains')]);
    expect(f.count, 2);
    expect(f.matches(a), isFalse);
    expect(f.matching(any: true).matches(a), isTrue);
    expect(f.matching(any: true).matches(b), isTrue);
    expect(f.matching(any: true).matches(v), isFalse);
    expect(const PhotoFilter().matches(v), isTrue);
  });
}
