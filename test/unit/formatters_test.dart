import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/formatters.dart';
import 'package:wiremit_app/domain/models.dart';

void main() {
  group('money', () {
    for (final (minor, expected) in [
      (0, 'USD 0.00'),
      (5, 'USD 0.05'),
      (10000, 'USD 100.00'),
      (99999, 'USD 999.99'),
      (124050, 'USD 1,240.50'),
      (123456789, 'USD 1,234,567.89'),
      (-124050, '-USD 1,240.50'),
    ]) {
      test('$minor minor units is $expected', () {
        expect(Formatters.money(Money(minor, 'USD')), expected);
      });
    }

    test('only incoming amounts carry a plus sign', () {
      const amount = Money(500, 'USD');
      expect(
        Formatters.signedMoney(amount, ActivityDirection.incoming),
        '+USD 5.00',
      );
      expect(
        Formatters.signedMoney(amount, ActivityDirection.outgoing),
        'USD 5.00',
      );
    });

    test('the hidden form has no digits', () {
      expect(
        Formatters.hiddenMoney(const Money(124050, 'USD')),
        isNot(contains(RegExp(r'\d'))),
      );
    });
  });

  group('dates', () {
    final now = DateTime(2026, 1, 1, 0, 30);

    test('uses calendar days, not 24 hour periods', () {
      expect(Formatters.day(DateTime(2026, 1, 1, 0, 5), now), 'Today');
      expect(Formatters.day(DateTime(2025, 12, 31, 23, 59), now), 'Yesterday');
    });

    test('adds the year only when it differs', () {
      expect(Formatters.day(DateTime(2025, 12, 30), now), '30 Dec 2025');
      expect(
        Formatters.day(DateTime(2026, 3, 4), DateTime(2026, 6, 1)),
        '4 Mar',
      );
    });

    test('combines day and padded time', () {
      expect(
        Formatters.dayAndTime(DateTime(2026, 1, 1, 0, 5), now),
        'Today, 00:05',
      );
    });

    test('greets by time of day', () {
      expect(Formatters.greeting(DateTime(2026, 1, 1, 11)), 'Good morning');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 12)), 'Good afternoon');
      expect(Formatters.greeting(DateTime(2026, 1, 1, 17)), 'Good evening');
    });
  });

  test('card, countdown and initials', () {
    expect(Formatters.expiry(8, 2029), '08/29');
    expect(Formatters.maskedNumber('4417'), '•••• •••• •••• 4417');
    expect(Formatters.countdown(42), '0:42');
    expect(Formatters.countdown(65), '1:05');
    expect(Formatters.initials('Rudo Moyo'), 'RM');
    expect(Formatters.initials('Tariro'), 'T');
    expect(Formatters.spokenDigits('4000 4417'), '4 0 0 0 4 4 1 7');
  });

  test('card secrets never print their contents', () {
    const secrets = CardSecrets(number: '4000 4417', securityCode: '123');
    expect('$secrets', isNot(contains(RegExp(r'\d'))));
  });
}
