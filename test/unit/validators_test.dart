import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/validators.dart';

void main() {
  test('a code is exactly six digits', () {
    expect(Validators.isCompleteCode('481205'), isTrue);
    expect(Validators.isCompleteCode('000000'), isTrue);
    expect(Validators.isCompleteCode('48120'), isFalse);
    expect(Validators.isCompleteCode('4812055'), isFalse);
    expect(Validators.isCompleteCode('48120a'), isFalse);
    expect(Validators.isCompleteCode(''), isFalse);
  });

  group('file details', () {
    test('accepts supported types in any case', () {
      for (final name in ['a.jpg', 'a.JPEG', 'a.png', 'my.scan.PDF']) {
        expect(Validators.fileMeta(name: name, size: 100), isNull);
      }
    });

    test('rejects other types and files with no extension', () {
      for (final name in ['a.heic', 'a.pdf.exe', 'pdf']) {
        expect(
          Validators.fileMeta(name: name, size: 100),
          FileProblem.unsupported,
        );
      }
    });

    test('allows exactly 5 MB and rejects one byte more', () {
      const limit = Validators.maxFileBytes;
      expect(Validators.fileMeta(name: 'a.pdf', size: limit), isNull);
      expect(
        Validators.fileMeta(name: 'a.pdf', size: limit + 1),
        FileProblem.tooLarge,
      );
    });
  });

  group('file content', () {
    test('recognises formats by signature', () {
      expect(
        Validators.formatOf(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0])),
        CaptureFormat.jpg,
      );
      expect(
        Validators.formatOf(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47])),
        CaptureFormat.png,
      );
      expect(
        Validators.formatOf(Uint8List.fromList('%PDF-1.7'.codeUnits)),
        CaptureFormat.pdf,
      );
    });

    test('rejects empty and disguised files', () {
      expect(Validators.fileContent(Uint8List(0)), FileProblem.unreadable);
      expect(
        Validators.fileContent(Uint8List.fromList('MZ program'.codeUnits)),
        FileProblem.unreadable,
      );
    });
  });
}
