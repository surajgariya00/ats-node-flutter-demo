import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ats_integration_demo/providers/events_provider.dart';

class EventsTab extends ConsumerWidget {
  const EventsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsProvider);

    return RefreshIndicator(
      onRefresh: () async => ref.read(eventsProvider.notifier).refresh(),
      child: eventsAsync.when(
        data: (events) {
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: events.isEmpty ? 2 : events.length + 1,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              if (i == 0) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Live activity feed',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Every stage update and application creates an event. This is your audit trail for investors and hiring teams.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (events.isEmpty) {
                return const ListTile(
                  leading: Icon(Icons.bolt),
                  title: Text('No events yet'),
                  subtitle: Text('Update a candidate stage or apply to a job.'),
                );
              }
              final e = events[i - 1];
              return ListTile(
                leading: const Icon(Icons.bolt),
                title: Text(e.type),
                subtitle: Text(e.createdAt),
                trailing: Text(e.id),
              );
            },
          );
        },
        error: (e, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Error: $e'),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
