import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ats_integration_demo/providers/candidates_provider.dart';
import 'package:ats_integration_demo/widgets/empty_state.dart';
import 'package:ats_integration_demo/widgets/metric_pill.dart';
import 'package:ats_integration_demo/widgets/stage_chip.dart';

class CandidatesTab extends ConsumerStatefulWidget {
  const CandidatesTab({super.key});

  @override
  ConsumerState<CandidatesTab> createState() => _CandidatesTabState();
}

class _CandidatesTabState extends ConsumerState<CandidatesTab> {
  String query = '';
  String stageFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final candAsync = ref.watch(candidatesProvider);

    return candAsync.when(
      data: (cands) {
        final stages = <String>{'All', ...cands.map((e) => e.stage)};
        final filtered = cands.where((c) {
          final okStage = stageFilter == 'All' ? true : c.stage == stageFilter;
          final okQuery = query.isEmpty
              ? true
              : (c.name.toLowerCase().contains(query.toLowerCase()) ||
                  c.email.toLowerCase().contains(query.toLowerCase()));
          return okStage && okQuery;
        }).toList();

        if (cands.isEmpty) {
          return EmptyState(
            title: 'No candidates synced yet',
            subtitle: 'Sync from ATS or apply to a job to create a candidate.',
            actionText: 'Sync candidates',
            onAction: () => ref.read(candidatesProvider.notifier).sync(),
          );
        }

        final uniqueStages = cands.map((c) => c.stage).toSet().length;
        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  MetricPill(label: 'Total candidates', value: cands.length.toString()),
                  MetricPill(label: 'Active stages', value: uniqueStages.toString()),
                  MetricPill(label: 'Filtered', value: filtered.length.toString()),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    'Candidate profiles reflect your ATS pipeline. Filter to highlight stage health and decision velocity.',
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
                        hintText: 'Search name/email',
                      ),
                      onChanged: (v) => setState(() => query = v.trim()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: stageFilter,
                    items: stages
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => stageFilter = v ?? 'All'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final c = filtered[i];
                    return ListTile(
                      title: Text(c.name),
                      subtitle: Text(c.email),
                      leading: StageChip(stage: c.stage),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/candidate/${c.id}'),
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
