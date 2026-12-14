import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/key_value_store.dart';
import 'package:wiremit_app/core/secure_capture_store.dart';
import 'package:wiremit_app/core/validators.dart';

void main() {
  late Directory root;
  late MemoryKeyValueStore keys;
  late EncryptedCaptureStore store;
  final photo = Uint8List.fromList('%PDF-1.7 Rudo Moyo passport'.codeUnits);

  setUp(() {
    root = Directory.systemTemp.createTempSync('captures');
    keys = MemoryKeyValueStore();
    store = EncryptedCaptureStore(keys, root: root);
  });

  tearDown(() => root.deleteSync(recursive: true));

  List<File> files() =>
      root.listSync(recursive: true).whereType<File>().toList();

  test('round trips and never writes the original bytes', () async {
    final ref = await store.save(photo);
    expect(ref.format, CaptureFormat.pdf);
    expect(await store.read(ref), photo);
    final stored = String.fromCharCodes(files().single.readAsBytesSync());
    expect(stored, isNot(contains('Rudo')));
    expect(stored, isNot(contains('%PDF')));
  });

  test('the same photo is stored differently each time', () async {
    await store.save(photo);
    await store.save(photo);
    final [first, second] = files();
    expect(first.readAsBytesSync(), isNot(second.readAsBytesSync()));
  });

  test('a changed file is refused', () async {
    final ref = await store.save(photo);
    final file = files().single;
    final bytes = file.readAsBytesSync();
    bytes[bytes.length ~/ 2] ^= 1;
    file.writeAsBytesSync(bytes);
    await expectLater(store.read(ref), throwsA(anything));
  });

  test('purge removes the files and the key', () async {
    final ref = await store.save(photo);
    await store.purge();
    expect(files(), isEmpty);
    expect(keys.values, isEmpty);
    await expectLater(store.read(ref), throwsStateError);
  });
}
