import '../domain/models.dart';

abstract final class Formatters {
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String money(Money money) {
    final absolute = money.minorUnits.abs();
    final digits = (absolute ~/ 100).toString();
    final grouped = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(',');
      grouped.write(digits[i]);
    }
    final cents = (absolute % 100).toString().padLeft(2, '0');
    final sign = money.minorUnits < 0 ? '-' : '';
    return '$sign${money.currency} $grouped.$cents';
  }

  static String hiddenMoney(Money money) => '${money.currency} ••••••';

  static String signedMoney(Money amount, ActivityDirection direction) =>
      direction == ActivityDirection.incoming
      ? '+${money(amount)}'
      : money(amount);

  static String time(DateTime date) =>
      '${_two(date.hour)}:${_two(date.minute)}';

  static String day(DateTime date, DateTime now) {
    final days = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    if (days == 0) return 'Today';
    if (days == 1) return 'Yesterday';
    final base = '${date.day} ${_months[date.month - 1]}';
    return date.year == now.year ? base : '$base ${date.year}';
  }

  static String dayAndTime(DateTime date, DateTime now) =>
      '${day(date, now)}, ${time(date)}';

  static String expiry(int month, int year) =>
      '${_two(month)}/${_two(year % 100)}';

  static String maskedNumber(String last4) => '•••• •••• •••• $last4';

  static String shortMasked(String last4) => '•••• $last4';

  static String countdown(int seconds) =>
      '${seconds ~/ 60}:${_two(seconds % 60)}';

  static String initials(String name) {
    final parts = name.split(' ').where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  static String greeting(DateTime now) => switch (now.hour) {
    < 12 => 'Good morning',
    < 17 => 'Good afternoon',
    _ => 'Good evening',
  };

  static String spokenDigits(String digits) =>
      digits.replaceAll(' ', '').split('').join(' ');

  static String _two(int value) => value.toString().padLeft(2, '0');
}
