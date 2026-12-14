import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/models.dart';
import 'dto.dart';
import 'repositories.dart';

class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    AssetBundle? bundle,
    this.delay = const Duration(milliseconds: 900),
    this.shouldFail = false,
    this.emptyActivity = false,
    DateTime Function()? clock,
  }) : _bundle = bundle ?? rootBundle,
       _clock = clock ?? DateTime.now;

  final AssetBundle _bundle;
  final Duration delay;
  final bool shouldFail;
  final bool emptyActivity;
  final DateTime Function() _clock;

  static const recentCount = 5;

  @override
  Future<Dashboard> loadDashboard() async {
    final activity = await loadActivity();
    final dto = DashboardDto.fromJson(await _read('dashboard.json'));
    return dto.toDomain(activity.take(recentCount).toList());
  }

  @override
  Future<List<ActivityItem>> loadActivity() async {
    await Future<void>.delayed(delay);
    if (shouldFail) {
      throw const RepositoryException('Simulated connection failure');
    }
    if (emptyActivity) return const [];
    final now = _clock();
    final json = await _read('activity.json');
    return [
      for (final item in json['items']! as List<Object?>)
        ActivityDto.fromJson(item! as Json).toDomain(now),
    ];
  }

  Future<Json> _read(String file) async =>
      jsonDecode(await _bundle.loadString('assets/data/$file')) as Json;
}

class MockCardRepository implements CardRepository {
  const MockCardRepository({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;

  @override
  Future<CardSecrets> loadSecrets(String cardId) async {
    await Future<void>.delayed(delay);
    return const CardSecrets(
      number: '4000 0000 0000 4417',
      securityCode: '123',
    );
  }
}

class MockWalletRepository implements WalletRepository {
  const MockWalletRepository({
    this.delay = const Duration(milliseconds: 900),
    this.eligible = true,
  });

  static const rejectedCode = '000000';

  final Duration delay;
  final bool eligible;

  @override
  Future<void> sendCode() => Future.delayed(delay ~/ 3);

  @override
  Future<CodeResult> verifyCode(String code) async {
    await Future<void>.delayed(delay);
    return code == rejectedCode ? CodeResult.rejected : CodeResult.accepted;
  }

  @override
  Future<void> provision(String cardId) async {
    await Future<void>.delayed(delay * 2);
    if (!eligible) throw const CardNotEligibleException();
  }
}

class MockIdentityRepository implements IdentityRepository {
  const MockIdentityRepository({
    this.delay = const Duration(milliseconds: 1400),
    this.shouldFail = false,
  });

  final Duration delay;
  final bool shouldFail;

  @override
  Future<void> submit({
    required DocumentType type,
    required Uint8List document,
    required Uint8List selfie,
  }) async {
    await Future<void>.delayed(delay);
    if (shouldFail) {
      throw const RepositoryException('Simulated submission failure');
    }
  }
}
