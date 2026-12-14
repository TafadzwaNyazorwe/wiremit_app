import 'dart:typed_data';

import '../domain/models.dart';

class RepositoryException implements Exception {
  const RepositoryException(this.message);

  final String message;

  @override
  String toString() => 'RepositoryException: $message';
}

abstract interface class DashboardRepository {
  Future<Dashboard> loadDashboard();

  Future<List<ActivityItem>> loadActivity();
}

abstract interface class CardRepository {
  Future<CardSecrets> loadSecrets(String cardId);
}

enum CodeResult { accepted, rejected }

class CardNotEligibleException implements Exception {
  const CardNotEligibleException();
}

abstract interface class WalletRepository {
  Future<void> sendCode();

  Future<CodeResult> verifyCode(String code);

  Future<void> provision(String cardId);
}

abstract interface class IdentityRepository {
  Future<void> submit({
    required DocumentType type,
    required Uint8List document,
    required Uint8List selfie,
  });
}
