import '../domain/models.dart';

typedef Json = Map<String, Object?>;

class CustomerDto {
  CustomerDto.fromJson(Json json)
    : id = json['id']! as String,
      firstName = json['first_name']! as String,
      lastName = json['last_name']! as String,
      phoneMasked = json['phone_masked']! as String;

  final String id;
  final String firstName;
  final String lastName;
  final String phoneMasked;

  Customer toDomain() => Customer(
    id: id,
    firstName: firstName,
    lastName: lastName,
    maskedPhone: phoneMasked,
  );
}

class MoneyDto {
  MoneyDto.fromJson(Json json)
    : amountMinor = json['amount_minor']! as int,
      currency = json['currency']! as String;

  final int amountMinor;
  final String currency;

  Money toDomain() => Money(amountMinor, currency);
}

class CardDto {
  CardDto.fromJson(Json json)
    : id = json['id']! as String,
      product = json['product']! as String,
      last4 = json['last4']! as String,
      expiryMonth = json['expiry_month']! as int,
      expiryYear = json['expiry_year']! as int;

  final String id;
  final String product;
  final String last4;
  final int expiryMonth;
  final int expiryYear;

  PaymentCard toDomain() => PaymentCard(
    id: id,
    product: product,
    last4: last4,
    expiryMonth: expiryMonth,
    expiryYear: expiryYear,
  );
}

class ActivityDto {
  ActivityDto.fromJson(Json json)
    : id = json['id']! as String,
      name = json['name']! as String,
      money = MoneyDto.fromJson(json),
      direction = json['direction']! as String,
      status = json['status']! as String,
      minutesAgo = json['minutes_ago']! as int;

  final String id;
  final String name;
  final MoneyDto money;
  final String direction;
  final String status;
  final int minutesAgo;

  ActivityItem toDomain(DateTime now) => ActivityItem(
    id: id,
    name: name,
    amount: money.toDomain(),
    direction: direction == 'in'
        ? ActivityDirection.incoming
        : ActivityDirection.outgoing,
    status: ActivityStatus.values.byName(status),
    date: now.subtract(Duration(minutes: minutesAgo)),
  );
}

class DashboardDto {
  DashboardDto.fromJson(Json json)
    : customer = CustomerDto.fromJson(json['customer']! as Json),
      balance = MoneyDto.fromJson(json['balance']! as Json),
      card = CardDto.fromJson(json['card']! as Json);

  final CustomerDto customer;
  final MoneyDto balance;
  final CardDto card;

  Dashboard toDomain(List<ActivityItem> recentActivity) => Dashboard(
    customer: customer.toDomain(),
    balance: balance.toDomain(),
    card: card.toDomain(),
    recentActivity: recentActivity,
  );
}
