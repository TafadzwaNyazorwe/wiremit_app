import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import 'activity_controller.dart';
import 'activity_row.dart';

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(activityEntriesProvider);
    final filter = ref.watch(activityFilterProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WmAppBar(title: 'Activity'),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            WmSpace.screen,
            WmSpace.sm,
            WmSpace.screen,
            WmSpace.sm,
          ),
          child: WmSegmentedControl(
            semanticLabel: 'Filter activity',
            options: {for (final f in ActivityFilter.values) f: f.label},
            selected: filter,
            onChanged: (value) =>
                ref.read(activityFilterProvider.notifier).state = value,
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: context.wm.colors.primaryInk,
            backgroundColor: context.wm.colors.surface,
            onRefresh: () async {
              try {
                ref.invalidate(activityProvider);
                await ref.read(activityProvider.future);
              } on Exception {
                return;
              }
            },
            child: switch (entries) {
              AsyncValue(hasError: true, isLoading: false) => _Centered(
                WmMessage(
                  icon: WmIcons.alert,
                  tone: WmTone.error,
                  title: 'We could not load your activity',
                  body: 'Your money is safe. Check your connection.',
                  actions: [
                    WmButton.primary(
                      label: 'Try again',
                      onPressed: () => ref.invalidate(activityProvider),
                    ),
                  ],
                ),
              ),
              AsyncValue(:final value?) =>
                value.isEmpty
                    ? const _Centered(
                        WmMessage(
                          icon: WmIcons.activity,
                          title: 'Nothing here yet',
                          body: 'Payments you send and receive show up here.',
                        ),
                      )
                    : _ActivityList(value, key: PageStorageKey(filter)),
              _ => const _ActivitySkeleton(),
            },
          ),
        ),
      ],
    );
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList(this.entries, {super.key});

  final List<ActivityEntry> entries;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        WmSpace.screen,
        0,
        WmSpace.screen,
        WmSpace.xl,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) => switch (entries[index]) {
        ActivityDay(:final label) => Padding(
          padding: const EdgeInsets.only(top: WmSpace.lg, bottom: WmSpace.xs),
          child: Semantics(
            header: true,
            child: Text(label, style: context.wm.text.caption),
          ),
        ),
        final ActivityRowData row => ActivityRow(row),
      },
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(
      horizontal: WmSpace.screen,
      vertical: WmSpace.xxl * 2,
    ),
    children: [child],
  );
}

class _ActivitySkeleton extends StatelessWidget {
  const _ActivitySkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.symmetric(horizontal: WmSpace.screen),
    children: [
      WmSkeletonGroup(
        label: 'Loading activity',
        child: Column(
          children: [for (var i = 0; i < 8; i++) const ActivityRowSkeleton()],
        ),
      ),
    ],
  );
}
