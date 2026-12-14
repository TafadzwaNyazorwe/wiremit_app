import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters.dart';
import '../../domain/models.dart';

enum ActivityFilter {
  all('All'),
  incoming('Money in'),
  outgoing('Money out');

  const ActivityFilter(this.label);

  final String label;

  bool accepts(ActivityItem item) => switch (this) {
    all => true,
    incoming => item.direction == ActivityDirection.incoming,
    outgoing => item.direction == ActivityDirection.outgoing,
  };
}

sealed class ActivityEntry {
  const ActivityEntry();
}

@immutable
class ActivityDay extends ActivityEntry {
  const ActivityDay(this.label);

  final String label;
}

@immutable
class ActivityRowData extends ActivityEntry {
  const ActivityRowData({
    required this.id,
    required this.name,
    required this.initials,
    required this.when,
    required this.amount,
    required this.status,
  });

  factory ActivityRowData.from(
    ActivityItem item,
    DateTime now, {
    bool includeDay = false,
  }) => ActivityRowData(
    id: item.id,
    name: item.name,
    initials: Formatters.initials(item.name),
    when: includeDay
        ? Formatters.dayAndTime(item.date, now)
        : Formatters.time(item.date),
    amount: Formatters.signedMoney(item.amount, item.direction),
    status: item.status,
  );

  final String id;
  final String name;
  final String initials;
  final String when;
  final String amount;
  final ActivityStatus status;
}

List<ActivityEntry> buildActivityEntries(
  List<ActivityItem> items,
  ActivityFilter filter,
  DateTime now,
) {
  final entries = <ActivityEntry>[];
  String? currentDay;
  for (final item in items.where(filter.accepts)) {
    final day = Formatters.day(item.date, now);
    if (day != currentDay) {
      entries.add(ActivityDay(day));
      currentDay = day;
    }
    entries.add(ActivityRowData.from(item, now));
  }
  return entries;
}

final activityFilterProvider = StateProvider<ActivityFilter>(
  (ref) => ActivityFilter.all,
);

final activityProvider = FutureProvider<List<ActivityItem>>(
  (ref) => ref.watch(dashboardRepositoryProvider).loadActivity(),
);

final activityEntriesProvider = Provider<AsyncValue<List<ActivityEntry>>>((
  ref,
) {
  final filter = ref.watch(activityFilterProvider);
  final now = ref.watch(clockProvider)();
  return ref
      .watch(activityProvider)
      .whenData((items) => buildActivityEntries(items, filter, now));
});
