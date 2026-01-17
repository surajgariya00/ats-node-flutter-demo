import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ats_integration_demo/core/api_client.dart';
import 'package:ats_integration_demo/providers/jobs_provider.dart';
import 'package:ats_integration_demo/widgets/empty_state.dart';
import 'package:ats_integration_demo/widgets/metric_pill.dart';
import 'package:ats_integration_demo/widgets/status_pill.dart';
import 'package:ats_integration_demo/widgets/dialogs/new_job_dialog.dart';

class JobsTab extends ConsumerStatefulWidget {
  const JobsTab({super.key});

  @override
  ConsumerState<JobsTab> createState() => _JobsTabState();
}

class _JobsTabState extends ConsumerState<JobsTab> {
  String query = '';
  String statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final jobsAsync = ref.watch(jobsProvider);

    return jobsAsync.when(
      data: (jobs) {
        if (jobs.isEmpty) {
          return EmptyState(
            title: 'No jobs synced yet',
            subtitle: 'Sync from ATS or post a demo job to get started.',
            actionText: 'Sync jobs',
            onAction: () => ref.read(jobsProvider.notifier).sync(),
          );
        }

        final statuses = <String>{'All', ...jobs.map((e) => e.status)};
        final filtered = jobs.where((job) {
          final okStatus =
              statusFilter == 'All' ? true : job.status == statusFilter;
          final okQuery = query.isEmpty
              ? true
              : job.title.toLowerCase().contains(query.toLowerCase()) ||
                  job.location.toLowerCase().contains(query.toLowerCase());
          return okStatus && okQuery;
        }).toList();

        final openCount =
            jobs.where((job) => job.status.toLowerCase() == 'open').length;
        final departments = jobs.map((job) => job.department).toSet().length;
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  MetricPill(label: 'Total roles', value: jobs.length.toString()),
                  MetricPill(label: 'Open roles', value: openCount.toString()),
                  MetricPill(
                    label: 'Departments',
                    value: departments.toString(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    'Hiring overview pulled directly from your ATS. Use demo actions to show push + sync in real time.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search title or location',
                      ),
                      onChanged: (v) => setState(() => query = v.trim()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: statusFilter,
                    items: statuses
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => statusFilter = v ?? 'All'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  FilledButton.tonal(
                    onPressed: () => ref.read(jobsProvider.notifier).sync(),
                    child: const Text('Sync'),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: () async {
                      final payload = await showDialog<NewJobPayload>(
                        context: context,
                        builder: (_) => const NewJobDialog(),
                      );
                      if (payload == null) return;

                      try {
                        await ref.read(apiClientProvider).createJob(
                              title: payload.title,
                              department: payload.department,
                              location: payload.location,
                            );
                        await ref.read(jobsProvider.notifier).sync();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Job created and pushed to ATS'),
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
                    child: const Text('Post job (Demo)'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final job = filtered[i];
                    return ListTile(
                      title: Text(job.title),
                      subtitle: Text('${job.department} • ${job.location}'),
                      leading: StatusPill(status: job.status),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/job/${job.id}'),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
      error: (e, _) => Center(child: Text('Error: $e')),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }
}
