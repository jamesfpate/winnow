import 'package:flutter_test/flutter_test.dart';
import 'package:winnow/models.dart';

void main() {
  test('a JPEG takes its RAW and sidecars, by name in the same folder', () {
    final g = groupSiblings(
      ['/a/IMG_1.JPG', '/a/IMG_1.CR2', '/a/IMG_2.jpg', '/b/IMG_1.CR2', '/a/IMG_3.NEF'],
      ['/a/IMG_1.xmp', '/b/IMG_1.CR2.xmp', '/a/IMG_3.NEF.xmp', '/a/lonely.xmp'],
    );
    expect(g, {
      '/a/IMG_1.JPG': ['/a/IMG_1.CR2', '/a/IMG_1.xmp'],
      '/a/IMG_2.jpg': <String>[],
      '/b/IMG_1.CR2': ['/b/IMG_1.CR2.xmp'],
      '/a/IMG_3.NEF': ['/a/IMG_3.NEF.xmp'],
    });
  });

  test('videos and same-named different photos stay apart', () {
    final g = groupSiblings(['/a/IMG_4.HEIC', '/a/IMG_4.MOV', '/a/x.jpg', '/a/x.png'], []);
    expect(g.keys.toSet(), {'/a/IMG_4.HEIC', '/a/IMG_4.MOV', '/a/x.jpg', '/a/x.png'});
    expect(g.values.every((e) => e.isEmpty), isTrue);
  });
}
