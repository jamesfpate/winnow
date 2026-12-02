import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:winnow/db.dart';

void main() {
  test('the old app ID\'s data folder is copied into the new one once', () async {
    final root = await Directory.systemTemp.createTemp('winnow');
    final old = Directory(p.join(root.path, 'net.jamespate.winnow'));
    await File(p.join(old.path, 'winnow.db')).create(recursive: true);
    await File(p.join(old.path, 'winnow.db')).writeAsString('old');
    await File(p.join(old.path, 'cache', 'x')).create(recursive: true);
    final now = p.join(root.path, 'photos.winnow');
    await Db.moveFromOldId(now);
    expect(await File(p.join(now, 'winnow.db')).readAsString(), 'old');
    expect(await File(p.join(now, 'cache', 'x')).exists(), isTrue);
    // Already there: left alone.
    await File(p.join(old.path, 'winnow.db')).writeAsString('older');
    await Db.moveFromOldId(now);
    expect(await File(p.join(now, 'winnow.db')).readAsString(), 'old');
    await root.delete(recursive: true);
  });
}
