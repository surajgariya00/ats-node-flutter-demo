import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ats_integration_demo/core/backend.dart';
import 'package:ats_integration_demo/providers/candidates_provider.dart';
import 'package:ats_integration_demo/providers/connection_provider.dart';
import 'package:ats_integration_demo/providers/events_provider.dart';
import 'package:ats_integration_demo/providers/jobs_provider.dart';
import 'package:ats_integration_demo/widgets/info_card.dart';

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conn = ref.watch(connectionProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        InfoCard(
          title: 'Connection',
          body: 'Connected: ${conn.connected}\n'
              'Provider: ${conn.provider?.name ?? "N/A"}\n'
              'Connection ID: ${conn.connectionId ?? "N/A"}\n'
              'Backend: $backendBaseUrl',
        ),
        const SizedBox(height: 12),
        InfoCard(
          title: 'Data posture',
          body: 'ATS data is fetched on demand and mapped into a clean pipeline view. Event logs provide a verifiable audit trail for every update.',
        ),
        const SizedBox(height: 12),
        FilledButton.tonal(
          onPressed: () async {
            ref.read(connectionProvider.notifier).state =
                AtsConnectionState.empty;
            ref.invalidate(jobsProvider);
            ref.invalidate(candidatesProvider);
            ref.invalidate(eventsProvider);
            if (context.mounted) context.go('/onboarding');
          },
          child: const Text('Disconnect'),
        ),
      ],
    );
  }
}
