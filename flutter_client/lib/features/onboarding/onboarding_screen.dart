import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ats_integration_demo/core/backend.dart';
import 'package:ats_integration_demo/providers/providers_list_provider.dart';
import 'package:ats_integration_demo/widgets/app_background.dart';
import 'package:ats_integration_demo/widgets/flow_step_card.dart';
import 'package:ats_integration_demo/widgets/metric_pill.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  String? _selectedProviderId;

  @override
  Widget build(BuildContext context) {
    final providers = ref.watch(providersListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
          children: [
            Text(
              'ATS Integration Studio',
              style: theme.textTheme.displayMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Ship a hiring data layer your team can trust. Connect your ATS, sync jobs + candidates, and orchestrate updates in minutes.',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Backend: $backendBaseUrl',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: const [
                MetricPill(label: 'Time to connect', value: '< 5 min'),
                MetricPill(label: 'ATS sync coverage', value: 'Jobs + Candidates'),
                MetricPill(label: 'Stage updates', value: 'Realtime'),
              ],
            ),
            const SizedBox(height: 24),
            providers.when(
              data: (list) {
                if (list.isEmpty) {
                  return const Center(
                    child: Text('No providers returned by backend.'),
                  );
                }
                final selectedId = _selectedProviderId ?? list.first.id;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Choose your ATS',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'We will tailor the connection flow and data sync based on your ATS provider.',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          value: selectedId,
                          decoration: const InputDecoration(
                            labelText: 'ATS provider',
                          ),
                          items: list
                              .map(
                                (p) => DropdownMenuItem(
                                  value: p.id,
                                  child: Text('${p.name} (${p.authType})'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedProviderId = v),
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => context.push('/connect/$selectedId'),
                          child: const Text('Continue to connection'),
                        ),
                      ],
                    ),
                  ),
                );
              },
              error: (e, _) => Center(child: Text('Error: $e')),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
            const SizedBox(height: 20),
            Text(
              'How it works',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const FlowStepCard(
              step: '1',
              title: 'Connect your ATS securely',
              body: 'Choose OAuth or API token. We store the connection ID and handle authentication securely.',
            ),
            const FlowStepCard(
              step: '2',
              title: 'Sync jobs + candidates',
              body: 'Pull positions and candidate pipelines to build a unified hiring view.',
            ),
            const FlowStepCard(
              step: '3',
              title: 'Push updates back',
              body: 'Update stages, add applications, and keep teams in sync without switching tools.',
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Why investors like this', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Clear integration surface, fast time-to-value, and a demo flow that proves data integrity from ATS to product dashboards.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
