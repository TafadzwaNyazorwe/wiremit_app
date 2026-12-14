import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import 'validators.dart';

sealed class PickResult {
  const PickResult();
}

class PickCancelled extends PickResult {
  const PickCancelled();
}

class PickRejected extends PickResult {
  const PickRejected(this.problem);

  final FileProblem problem;
}

class PickSuccess extends PickResult {
  const PickSuccess(this.bytes);

  final Uint8List bytes;
}

abstract interface class DocumentPicker {
  Future<PickResult> pick();
}

class DeviceDocumentPicker implements DocumentPicker {
  const DeviceDocumentPicker();

  @override
  Future<PickResult> pick() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (file == null) return const PickCancelled();
      final meta = Validators.fileMeta(
        name: file.name,
        size: await file.length(),
      );
      if (meta != null) return PickRejected(meta);
      final bytes = await file.readAsBytes();
      final content = Validators.fileContent(bytes);
      return content == null ? PickSuccess(bytes) : PickRejected(content);
    } on Exception {
      return const PickRejected(FileProblem.unreadable);
    } finally {
      await _clearCopies();
    }
  }

  Future<void> _clearCopies() async {
    try {
      await FilePicker.clearTemporaryFiles();
    } on Object {
      return;
    }
  }
}
