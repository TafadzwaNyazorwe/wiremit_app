import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/preferences.dart';
import '../../app/providers.dart';
import '../../core/document_picker.dart';
import '../../core/secure_capture_store.dart';
import '../../domain/models.dart';

enum IdentityStep { document, liveness, livenessFailed, review, submitted }

enum LivenessFailure { notRecognised, timedOut, camera }

@immutable
class IdentityFlowState {
  const IdentityFlowState({
    this.step = IdentityStep.document,
    this.type = DocumentType.passport,
    this.document,
    this.selfie,
    this.consent = false,
    this.busy = false,
    this.error,
    this.livenessFailure,
  });

  final IdentityStep step;
  final DocumentType type;
  final CaptureRef? document;
  final CaptureRef? selfie;
  final bool consent;
  final bool busy;
  final String? error;
  final LivenessFailure? livenessFailure;

  bool get hasCaptures => document != null || selfie != null;

  bool get canSubmit => document != null && selfie != null && consent && !busy;

  IdentityFlowState copyWith({
    IdentityStep? step,
    DocumentType? type,
    CaptureRef? Function()? document,
    CaptureRef? Function()? selfie,
    bool? consent,
    bool? busy,
    String? Function()? error,
    LivenessFailure? livenessFailure,
  }) => IdentityFlowState(
    step: step ?? this.step,
    type: type ?? this.type,
    document: document == null ? this.document : document(),
    selfie: selfie == null ? this.selfie : selfie(),
    consent: consent ?? this.consent,
    busy: busy ?? this.busy,
    error: error == null ? this.error : error(),
    livenessFailure: livenessFailure ?? this.livenessFailure,
  );
}

class IdentityController extends AutoDisposeNotifier<IdentityFlowState> {
  late CaptureStore _store;
  bool _disposed = false;

  @override
  IdentityFlowState build() {
    _disposed = false;
    _store = ref.read(captureStoreProvider);
    final store = _store;
    ref.onDispose(() {
      _disposed = true;
      unawaited(store.purge().catchError((Object _) {}));
    });
    return const IdentityFlowState();
  }

  Future<void> selectType(DocumentType type) async {
    if (type == state.type || state.busy) return;
    final previous = state.document;
    state = state.copyWith(type: type, document: () => null, error: () => null);
    if (previous != null) await _store.delete(previous);
  }

  Future<void> captureDocument(Future<Uint8List> Function() capture) =>
      _saveDocument(capture, 'We could not take that photo. Try again.');

  Future<void> uploadDocument() async {
    if (state.busy) return;
    state = state.copyWith(busy: true, error: () => null);
    final result = await ref.read(documentPickerProvider).pick();
    if (_disposed) return;
    state = state.copyWith(busy: false);
    switch (result) {
      case PickCancelled():
        return;
      case PickRejected(:final problem):
        state = state.copyWith(error: () => problem.message);
      case PickSuccess(:final bytes):
        await _saveDocument(
          () async => bytes,
          'We could not save that file. Try again.',
        );
    }
  }

  Future<void> _saveDocument(
    Future<Uint8List> Function() source,
    String failureMessage,
  ) async {
    if (state.busy) return;
    state = state.copyWith(busy: true, error: () => null);
    try {
      final ref = await _store.save(await source());
      if (_disposed) {
        await _store.purge();
        return;
      }
      final previous = state.document;
      state = state.copyWith(document: () => ref, busy: false);
      if (previous != null) await _store.delete(previous);
    } on Object {
      if (_disposed) return;
      state = state.copyWith(busy: false, error: () => failureMessage);
    }
  }

  Future<void> discardDocument() async {
    final previous = state.document;
    state = state.copyWith(document: () => null, error: () => null);
    if (previous != null) await _store.delete(previous);
  }

  void acceptDocument() {
    if (state.document == null) return;
    state = state.copyWith(
      step: state.selfie == null ? IdentityStep.liveness : IdentityStep.review,
    );
  }

  Future<void> livenessPassed(Future<Uint8List>? capture) async {
    try {
      if (capture == null) throw StateError('No selfie captured');
      final ref = await _store.save(await capture);
      if (_disposed) {
        await _store.purge();
        return;
      }
      state = state.copyWith(selfie: () => ref, step: IdentityStep.review);
    } on Object {
      livenessFailed(LivenessFailure.camera);
    }
  }

  void livenessFailed(LivenessFailure failure) {
    if (_disposed) return;
    state = state.copyWith(
      step: IdentityStep.livenessFailed,
      livenessFailure: failure,
    );
  }

  void retryLiveness() => state = state.copyWith(step: IdentityStep.liveness);

  Future<void> retakeDocument() async {
    state = state.copyWith(step: IdentityStep.document, consent: false);
    await discardDocument();
  }

  Future<void> retakeSelfie() async {
    final previous = state.selfie;
    state = state.copyWith(
      step: IdentityStep.liveness,
      selfie: () => null,
      consent: false,
    );
    if (previous != null) await _store.delete(previous);
  }

  void setConsent(bool value) => state = state.copyWith(consent: value);

  Future<void> submit() async {
    if (!state.canSubmit) return;
    state = state.copyWith(busy: true, error: () => null);
    try {
      await ref
          .read(identityRepositoryProvider)
          .submit(
            type: state.type,
            document: await _store.read(state.document!),
            selfie: await _store.read(state.selfie!),
          );
    } on Object {
      if (_disposed) return;
      state = state.copyWith(
        busy: false,
        error: () =>
            'We could not send your photos. They are still safe on this phone.',
      );
      return;
    }
    if (_disposed) return;
    await _store.purge().catchError((Object _) {});
    if (_disposed) return;
    ref.read(preferencesProvider.notifier).setIdentity(IdentityStatus.inReview);
    state = IdentityFlowState(step: IdentityStep.submitted, type: state.type);
  }
}

final identityControllerProvider =
    AutoDisposeNotifierProvider<IdentityController, IdentityFlowState>(
      IdentityController.new,
    );
