import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'key_value_store.dart';
import 'validators.dart';

class CaptureRef {
  const CaptureRef({required this.id, required this.format});

  final String id;
  final CaptureFormat format;
}

abstract interface class CaptureStore {
  Future<CaptureRef> save(Uint8List bytes);

  Future<Uint8List> read(CaptureRef ref);

  Future<void> delete(CaptureRef ref);

  Future<void> purge();
}

class EncryptedCaptureStore implements CaptureStore {
  EncryptedCaptureStore(this._keys, {Directory? root})
    : _directory = Directory(
        '${(root ?? Directory.systemTemp).path}/identity_captures',
      );

  static const keyName = 'identity_capture_key';

  final KeyValueStore _keys;
  final Directory _directory;
  int _sequence = 0;

  File _file(String id) => File('${_directory.path}/$id.bin');

  @override
  Future<CaptureRef> save(Uint8List bytes) async {
    final format = Validators.formatOf(bytes);
    if (format == null) throw const FormatException('Unsupported capture');
    final key = await _loadOrCreateKey();
    final sealed = await Isolate.run(() => _seal(bytes, key));
    final id = '${DateTime.now().microsecondsSinceEpoch}_${_sequence++}';
    await _directory.create(recursive: true);
    await _file(id).writeAsBytes(sealed, flush: true);
    return CaptureRef(id: id, format: format);
  }

  @override
  Future<Uint8List> read(CaptureRef ref) async {
    final stored = await _keys.read(keyName);
    if (stored == null) throw StateError('Capture key is gone');
    final key = base64Decode(stored);
    final sealed = await _file(ref.id).readAsBytes();
    return Isolate.run(() => _open(sealed, key));
  }

  @override
  Future<void> delete(CaptureRef ref) async {
    final file = _file(ref.id);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> purge() async {
    await _keys.delete(keyName);
    if (await _directory.exists()) await _directory.delete(recursive: true);
  }

  Future<List<int>> _loadOrCreateKey() async {
    final stored = await _keys.read(keyName);
    if (stored != null) return base64Decode(stored);
    final key = await AesGcm.with256bits().newSecretKey();
    final bytes = await key.extractBytes();
    await _keys.write(keyName, base64Encode(bytes));
    return bytes;
  }

  static Future<Uint8List> _seal(Uint8List bytes, List<int> key) async {
    final box = await AesGcm.with256bits().encrypt(
      bytes,
      secretKey: SecretKey(key),
    );
    return box.concatenation();
  }

  static Future<Uint8List> _open(Uint8List sealed, List<int> key) async {
    final box = SecretBox.fromConcatenation(
      sealed,
      nonceLength: AesGcm.defaultNonceLength,
      macLength: AesGcm.with256bits().macAlgorithm.macLength,
    );
    final clear = await AesGcm.with256bits().decrypt(
      box,
      secretKey: SecretKey(key),
    );
    return Uint8List.fromList(clear);
  }
}
