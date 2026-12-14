import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/preferences.dart';
import '../../app/providers.dart';
import '../../core/validators.dart';
import '../../data/repositories.dart';
import '../../domain/models.dart';

enum WalletStep { confirm, adding, added, failed }

enum WalletFailure { tooManyCodes, notEligible, connection }

@immutable
class WalletFlowState {
  const WalletFlowState({
    this.step = WalletStep.confirm,
    this.code = '',
    this.termsAccepted = false,
    this.verifying = false,
    this.attemptsLeft = WalletController.maxAttempts,
    this.resendSeconds = 0,
    this.error,
    this.failure,
  });

  final WalletStep step;
  final String code;
  final bool termsAccepted;
  final bool verifying;
  final int attemptsLeft;
  final int resendSeconds;
  final String? error;
  final WalletFailure? failure;

  bool get canSubmit =>
      Validators.isCompleteCode(code) && termsAccepted && !verifying;

  WalletFlowState copyWith({
    WalletStep? step,
    String? code,
    bool? termsAccepted,
    bool? verifying,
    int? attemptsLeft,
    int? resendSeconds,
    String? Function()? error,
    WalletFailure? failure,
  }) => WalletFlowState(
    step: step ?? this.step,
    code: code ?? this.code,
    termsAccepted: termsAccepted ?? this.termsAccepted,
    verifying: verifying ?? this.verifying,
    attemptsLeft: attemptsLeft ?? this.attemptsLeft,
    resendSeconds: resendSeconds ?? this.resendSeconds,
    error: error == null ? this.error : error(),
    failure: failure ?? this.failure,
  );
}

class WalletController extends AutoDisposeNotifier<WalletFlowState> {
  static const maxAttempts = 3;
  static const resendAfter = 45;

  Timer? _timer;
  bool _disposed = false;

  @override
  WalletFlowState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _timer?.cancel();
    });
    Future.microtask(_sendCode);
    return const WalletFlowState(resendSeconds: resendAfter);
  }

  void setCode(String value) =>
      state = state.copyWith(code: value, error: () => null);

  void setTerms(bool value) => state = state.copyWith(termsAccepted: value);

  Future<void> resend() async {
    if (state.resendSeconds > 0) return;
    state = state.copyWith(
      code: '',
      error: () => null,
      resendSeconds: resendAfter,
    );
    await _sendCode();
  }

  Future<void> restart() async {
    state = WalletFlowState(
      termsAccepted: state.termsAccepted,
      resendSeconds: resendAfter,
    );
    await _sendCode();
  }

  Future<void> submit(String cardId) async {
    if (!state.canSubmit) return;
    final repository = ref.read(walletRepositoryProvider);
    state = state.copyWith(verifying: true, error: () => null);
    try {
      final result = await repository.verifyCode(state.code);
      if (_disposed) return;
      if (result == CodeResult.rejected) {
        _rejectCode();
        return;
      }
      _timer?.cancel();
      state = state.copyWith(step: WalletStep.adding, verifying: false);
      await repository.provision(cardId);
      if (_disposed) return;
      ref.read(preferencesProvider.notifier).setWallet(WalletStatus.added);
      state = state.copyWith(step: WalletStep.added, code: '');
    } on CardNotEligibleException {
      _fail(WalletFailure.notEligible);
    } on Exception {
      _fail(WalletFailure.connection);
    }
  }

  void _rejectCode() {
    final left = state.attemptsLeft - 1;
    if (left == 0) {
      _fail(WalletFailure.tooManyCodes);
      return;
    }
    state = state.copyWith(
      code: '',
      verifying: false,
      attemptsLeft: left,
      error: () => left == 1
          ? 'That code is not right. You have 1 try left.'
          : 'That code is not right. You have $left tries left.',
    );
  }

  void _fail(WalletFailure failure) {
    if (_disposed) return;
    _timer?.cancel();
    state = state.copyWith(
      step: WalletStep.failed,
      verifying: false,
      code: '',
      failure: failure,
    );
  }

  Future<void> _sendCode() async {
    if (_disposed) return;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.resendSeconds - 1;
      if (left <= 0) timer.cancel();
      state = state.copyWith(resendSeconds: left < 0 ? 0 : left);
    });
    await ref.read(walletRepositoryProvider).sendCode();
  }
}

final walletControllerProvider =
    AutoDisposeNotifierProvider<WalletController, WalletFlowState>(
      WalletController.new,
    );
