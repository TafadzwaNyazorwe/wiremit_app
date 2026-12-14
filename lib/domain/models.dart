import 'package:flutter/foundation.dart';

@immutable
class Money {
  const Money(this.minorUnits, this.currency);

  final int minorUnits;
  final String currency;

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.minorUnits == minorUnits &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(minorUnits, currency);
}

@immutable
class Customer {
  const Customer({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.maskedPhone,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String maskedPhone;

  String get fullName => '$firstName $lastName';
}

@immutable
class PaymentCard {
  const PaymentCard({
    required this.id,
    required this.product,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
  });

  final String id;
  final String product;
  final String last4;
  final int expiryMonth;
  final int expiryYear;
}

class CardSecrets {
  const CardSecrets({required this.number, required this.securityCode});

  final String number;
  final String securityCode;

  @override
  String toString() => 'CardSecrets(redacted)';
}

enum ActivityDirection { incoming, outgoing }

enum ActivityStatus { pending, paid, failed, cancelled }

@immutable
class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.direction,
    required this.status,
    required this.date,
  });

  final String id;
  final String name;
  final Money amount;
  final ActivityDirection direction;
  final ActivityStatus status;
  final DateTime date;
}

@immutable
class Dashboard {
  const Dashboard({
    required this.customer,
    required this.balance,
    required this.card,
    required this.recentActivity,
  });

  final Customer customer;
  final Money balance;
  final PaymentCard card;
  final List<ActivityItem> recentActivity;
}

enum IdentityStatus { notStarted, inReview, verified }

enum WalletStatus { notAdded, added }

enum DocumentType {
  passport(
    'Passport',
    'Passport photo page',
    'Fit the photo page inside the frame',
  ),
  nationalId(
    'National ID',
    'National ID',
    'Fit the front of your ID inside the frame',
  ),
  licence(
    'Licence',
    'Driving licence',
    'Fit the front of your licence inside the frame',
  );

  const DocumentType(this.label, this.reviewTitle, this.framingHint);

  final String label;
  final String reviewTitle;
  final String framingHint;
}
