import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/app/preferences.dart';
import 'package:wiremit_app/core/key_value_store.dart';
import 'package:wiremit_app/data/mock_repositories.dart';
import 'package:wiremit_app/data/repositories.dart';
import 'package:wiremit_app/domain/models.dart';
import 'package:wiremit_app/features/activity/activity_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 12, 9, 41);

  MockDashboardRepository repository({bool fail = false}) =>
      MockDashboardRepository(
        delay: Duration.zero,
        shouldFail: fail,
        clock: () => now,
      );

  test('maps the bundled JSON to domain models', () async {
    final dashboard = await repository().loadDashboard();
    expect(dashboard.customer.fullName, 'Rudo Moyo');
    expect(dashboard.balance, const Money(124050, 'USD'));
    expect(dashboard.card.last4, '4417');
    expect(dashboard.recentActivity.first.name, 'Tariro M.');
    expect(dashboard.recentActivity.first.status, ActivityStatus.pending);
  });

  test('has 1,000 unique items, newest first', () async {
    final items = await repository().loadActivity();
    expect(items, hasLength(1000));
    expect(items.map((item) => item.id).toSet(), hasLength(1000));
    for (var i = 1; i < items.length; i++) {
      expect(items[i].date.isAfter(items[i - 1].date), isFalse);
    }
  });

  test('groups by day with one header per day', () async {
    final items = await repository().loadActivity();
    final entries = buildActivityEntries(items, ActivityFilter.incoming, now);
    final days = entries.whereType<ActivityDay>().map((day) => day.label);
    expect(days.toSet().length, days.length);
    expect(
      entries.whereType<ActivityRowData>().every(
        (row) => row.amount.startsWith('+'),
      ),
      isTrue,
    );
  });

  test('the failure switch throws a repository error', () {
    expect(
      repository(fail: true).loadDashboard(),
      throwsA(isA<RepositoryException>()),
    );
  });

  test('preferences survive a restart and ignore unknown values', () async {
    final stored = await Preferences.load(
      MemoryKeyValueStore({
        Preferences.balanceKey: 'true',
        Preferences.walletKey: 'added',
        Preferences.identityKey: 'nonsense',
      }),
    );
    expect(stored.balanceHidden, isTrue);
    expect(stored.wallet, WalletStatus.added);
    expect(stored.identity, IdentityStatus.notStarted);
  });
}
