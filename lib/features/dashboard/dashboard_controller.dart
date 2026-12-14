import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/models.dart';

@immutable
class DashboardState {
  const DashboardState({this.data, this.failed = false, this.loading = false});

  final Dashboard? data;
  final bool failed;
  final bool loading;
}

class DashboardController extends Notifier<DashboardState> {
  int _request = 0;

  @override
  DashboardState build() {
    ref.watch(dashboardRepositoryProvider);
    Future.microtask(refresh);
    return const DashboardState(loading: true);
  }

  Future<void> refresh() async {
    final request = ++_request;
    final previous = state.data;
    state = DashboardState(data: previous, loading: true);
    try {
      final data = await ref.read(dashboardRepositoryProvider).loadDashboard();
      if (request == _request) state = DashboardState(data: data);
    } on Exception {
      if (request == _request) {
        state = DashboardState(data: previous, failed: true);
      }
    }
  }
}

final dashboardProvider = NotifierProvider<DashboardController, DashboardState>(
  DashboardController.new,
);
