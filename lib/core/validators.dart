import 'dart:typed_data';

enum CaptureFormat { jpg, png, pdf }

enum FileProblem {
  unsupported('Choose a JPG, PNG or PDF file.'),
  tooLarge('That file is over 5 MB. Choose a smaller one.'),
  unreadable('We could not read that file. Try another one.');

  const FileProblem(this.message);

  final String message;
}

abstract final class Validators {
  static const codeLength = 6;
  static const maxFileBytes = 5 * 1024 * 1024;

  static bool isCompleteCode(String code) =>
      RegExp('^\\d{$codeLength}\$').hasMatch(code);

  static FileProblem? fileMeta({required String name, required int? size}) {
    final extension = name.split('.').last.toLowerCase();
    if (!name.contains('.') ||
        !const ['jpg', 'jpeg', 'png', 'pdf'].contains(extension)) {
      return FileProblem.unsupported;
    }
    if (size != null && size > maxFileBytes) return FileProblem.tooLarge;
    return null;
  }

  static FileProblem? fileContent(Uint8List bytes) {
    if (bytes.isEmpty) return FileProblem.unreadable;
    if (bytes.length > maxFileBytes) return FileProblem.tooLarge;
    return formatOf(bytes) == null ? FileProblem.unreadable : null;
  }

  static CaptureFormat? formatOf(Uint8List bytes) {
    bool startsWith(List<int> signature) {
      if (bytes.length < signature.length) return false;
      for (var i = 0; i < signature.length; i++) {
        if (bytes[i] != signature[i]) return false;
      }
      return true;
    }

    if (startsWith(const [0xFF, 0xD8, 0xFF])) return CaptureFormat.jpg;
    if (startsWith(const [0x89, 0x50, 0x4E, 0x47])) return CaptureFormat.png;
    if (startsWith(const [0x25, 0x50, 0x44, 0x46])) return CaptureFormat.pdf;
    return null;
  }
}
