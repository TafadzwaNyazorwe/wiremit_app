import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/device_services.dart';
import '../../domain/models.dart';

@immutable
class CardControls {
  const CardControls({
    this.frozen = false,
    this.contactless = true,
    this.online = true,
  });

  final bool frozen;
  final bool contactless;
  final bool online;

  CardControls copyWith({bool? frozen, bool? contactless, bool? online}) =>
      CardControls(
        frozen: frozen ?? this.frozen,
        contactless: contactless ?? this.contactless,
        online: online ?? this.online,
      );
}

class CardControlsController extends Notifier<CardControls> {
  @override
  CardControls build() => const CardControls();

  void setFrozen(bool value) => state = state.copyWith(frozen: value);

  void setContactless(bool value) => state = state.copyWith(contactless: value);

  void setOnline(bool value) => state = state.copyWith(online: value);
}

final cardControlsProvider =
    NotifierProvider<CardControlsController, CardControls>(
      CardControlsController.new,
    );

@immutable
class CardRevealState {
  const CardRevealState({
    this.secrets,
    this.secondsLeft = 0,
    this.busy = false,
    this.message,
  });

  final CardSecrets? secrets;
  final int secondsLeft;
  final bool busy;
  final String? message;

  bool get revealed => secrets != null;
}

class CardRevealController extends AutoDisposeNotifier<CardRevealState> {
  static const visibleSeconds = 30;

  Timer? _timer;
  bool _disposed = false;

  @override
  CardRevealState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _timer?.cancel();
    });
    return const CardRevealState();
  }

  Future<void> reveal(String cardId) async {
    if (state.busy || state.revealed) return;
    state = const CardRevealState(busy: true);
    final outcome = await ref
        .read(authenticatorProvider)
        .authenticate('Confirm it is you to show your card details');
    if (_disposed) return;
    if (outcome != AuthOutcome.success) {
      state = CardRevealState(message: _messageFor(outcome));
      return;
    }
    try {
      final secrets = await ref
          .read(cardRepositoryProvider)
          .loadSecrets(cardId);
      if (_disposed) return;
      state = CardRevealState(secrets: secrets, secondsLeft: visibleSeconds);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    } on Exception {
      if (_disposed) return;
      state = const CardRevealState(
        message: 'We could not load your details. Try again.',
      );
    }
  }

  void hide() {
    _timer?.cancel();
    if (state.revealed) state = const CardRevealState();
  }

  void _tick() {
    final left = state.secondsLeft - 1;
    if (left <= 0) {
      hide();
    } else {
      state = CardRevealState(secrets: state.secrets, secondsLeft: left);
    }
  }

  String? _messageFor(AuthOutcome outcome) => switch (outcome) {
    AuthOutcome.success || AuthOutcome.cancelled => null,
    AuthOutcome.notSetUp =>
      'Set up a screen lock on this phone to show your card details.',
    AuthOutcome.lockedOut =>
      'Too many attempts. Unlock your phone, then try again.',
    AuthOutcome.failed => 'We could not confirm it is you. Try again.',
  };
}

final cardRevealProvider =
    AutoDisposeNotifierProvider<CardRevealController, CardRevealState>(
      CardRevealController.new,
    );
