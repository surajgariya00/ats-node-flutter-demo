import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ats_integration_demo/core/api_client.dart';
import 'package:ats_integration_demo/models/candidate.dart';
import 'package:ats_integration_demo/models/job.dart';
import 'package:ats_integration_demo/providers/applications_provider.dart';
import 'package:ats_integration_demo/providers/candidates_provider.dart';
import 'package:ats_integration_demo/providers/events_provider.dart';
import 'package:ats_integration_demo/providers/jobs_provider.dart';
import 'package:ats_integration_demo/widgets/empty_inline.dart';
import 'package:ats_integration_demo/widgets/info_card.dart';
import 'package:ats_integration_demo/widgets/section_header.dart';
import 'package:ats_integration_demo/widgets/dialogs/stage_dialog.dart';

class CandidateDetailScreen extends ConsumerWidget {
  const CandidateDetailScreen({super.key, required this.candidateId});

  final String candidateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cands = ref.watch(candidatesProvider).value ?? [];
    final candidate = cands.firstWhere(
      (c) => c.id == candidateId,
      orElse: () => CandidateModel(
        id: candidateId,
        name: 'Candidate',
        email: 'N/A',
        stage: 'Applied',
      ),
    );

    final appsAsync = ref.watch(candidateApplicationsProvider(candidateId));

    return Scaffold(
      appBar: AppBar(title: Text(candidate.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InfoCard(
            title: 'Candidate',
            body: '${candidate.email}\nCurrent stage: ${candidate.stage}',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'Profile sync keeps recruiter notes and stage history aligned across tools.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SectionHeader(
            title: 'Update stage',
            trailing: FilledButton.tonal(
              onPressed: () async {
                final stage = await showDialog<String>(
                  context: context,
                  builder: (_) => const StageDialog(),
                );
                if (stage == null || stage.trim().isEmpty) return;

                try {
                  await ref.read(apiClientProvider).updateCandidateStage(
                        candidateId: candidateId,
                        stage: stage.trim(),
                      );
                  await ref.read(candidatesProvider.notifier).sync();
                  await ref.read(eventsProvider.notifier).refresh();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Stage updated and pushed to ATS'),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
              child: const Text('Change'),
            ),
          ),
          const SizedBox(height: 12),
          const SectionHeader(title: 'Applications'),
          const SizedBox(height: 8),
          appsAsync.when(
            data: (apps) {
              if (apps.isEmpty) {
                return const EmptyInline(
                  text: 'No application details available yet.',
                );
              }
              final jobs = ref.watch(jobsProvider).value ?? [];
              return Column(
                children: apps
                    .map(
                      (a) {
                        final jobTitle = a.jobTitle ??
                            jobs.firstWhere(
                              (j) => j.id == a.jobId,
                              orElse: () => JobModel(
                                id: a.jobId,
                                title: 'Role',
                                department: 'N/A',
                                location: 'N/A',
                                status: 'open',
                              ),
                            ).title;
                        return Card(
                          child: ListTile(
                            title: Text(jobTitle),
                            subtitle: Text('Stage: ${a.stage}'),
                            trailing: Text(a.createdAt),
                          ),
                        );
                      },
                    )
                    .toList(),
              );
            },
            error: (e, _) =>
                EmptyInline(text: 'Error loading candidate apps: $e'),
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
