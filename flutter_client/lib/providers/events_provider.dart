import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ats_integration_demo/core/api_client.dart';
import 'package:ats_integration_demo/models/event.dart';

final eventsProvider =
    AsyncNotifierProvider<EventsNotifier, List<EventModel>>(EventsNotifier.new);

class EventsNotifier extends AsyncNotifier<List<EventModel>> {
  @override
  Future<List<EventModel>> build() async => [];

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final api = ref.read(apiClientProvider);
      return api.fetchEvents();
    });
  }
}
