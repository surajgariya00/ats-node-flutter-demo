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
import 'package:ats_integration_demo/widgets/status_pill.dart';
import 'package:ats_integration_demo/widgets/dialogs/apply_dialog.dart';

class JobDetailScreen extends ConsumerWidget {
  const JobDetailScreen({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobs = ref.watch(jobsProvider).value ?? [];
    final job = jobs.firstWhere(
      (j) => j.id == jobId,
      orElse: () => JobModel(
        id: jobId,
        title: 'Job',
        department: 'N/A',
        location: 'N/A',
        status: 'open',
      ),
    );

    final appsAsync = ref.watch(jobApplicationsProvider(jobId));

    return Scaffold(
      appBar: AppBar(title: Text(job.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          InfoCard(
            title: 'Job summary',
            body: '${job.department}\n${job.location}\nStatus: ${job.status}',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  StatusPill(status: job.status),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Job ID: ${job.id}\nPipeline activity synced from ATS.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(
            title: 'Applications',
            trailing: FilledButton.tonal(
              onPressed: () async {
                final payload = await showDialog<ApplyPayload>(
                  context: context,
                  builder: (_) => ApplyDialog(jobTitle: job.title),
                );
                if (payload == null) return;

                try {
                  await ref.read(apiClientProvider).applyForJob(
                        jobId: jobId,
                        name: payload.name,
                        email: payload.email,
                      );
                  await ref.read(candidatesProvider.notifier).sync();
                  await ref.read(eventsProvider.notifier).refresh();
                  ref.invalidate(jobApplicationsProvider(jobId));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Candidate applied and pushed to ATS'),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Not implemented / Error'),
                        content: Text(e.toString()),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                  }
                }
              },
              child: const Text('Apply (Demo)'),
            ),
          ),
          const SizedBox(height: 8),
          appsAsync.when(
            data: (apps) {
              if (apps.isEmpty) {
                return const EmptyInline(
                  text: 'No applications yet. Use Apply (Demo) to create one.',
                );
              }
              final candidates = ref.watch(candidatesProvider).value ?? [];
              return Column(
                children: apps
                    .map(
                      (a) {
                        final candidate = candidates.firstWhere(
                          (c) => c.id == a.candidateId,
                          orElse: () => CandidateModel(
                            id: a.candidateId,
                            name: a.candidateName ?? 'Candidate',
                            email: a.candidateEmail ?? 'N/A',
                            stage: a.stage,
                          ),
                        );
                        return Card(
                          child: ListTile(
                            title: Text(candidate.name),
                            subtitle: Text(
                              '${candidate.email}\nStage: ${a.stage}',
                            ),
                            trailing: Text(a.createdAt),
                          ),
                        );
                      },
                    )
                    .toList(),
              );
            },
            error: (e, _) =>
                EmptyInline(text: 'Error loading applications: $e'),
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
