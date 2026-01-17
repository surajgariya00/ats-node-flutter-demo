import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ats_integration_demo/core/api_client.dart';
import 'package:ats_integration_demo/models/ats_provider.dart';
import 'package:ats_integration_demo/providers/candidates_provider.dart';
import 'package:ats_integration_demo/providers/connection_provider.dart';
import 'package:ats_integration_demo/providers/events_provider.dart';
import 'package:ats_integration_demo/providers/jobs_provider.dart';
import 'package:ats_integration_demo/providers/providers_list_provider.dart';
import 'package:ats_integration_demo/widgets/app_background.dart';
import 'package:ats_integration_demo/widgets/flow_step_card.dart';

class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key, required this.providerId});

  final String providerId;

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  bool _loading = false;
  String? _authUrl;
  String? _error;

  final _codeController = TextEditingController();
  final _apiKeyController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  AtsProviderModel? _providerFromList(List<AtsProviderModel> list) {
    try {
      return list.firstWhere((p) => p.id == widget.providerId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _startOAuth() async {
    setState(() {
      _loading = true;
      _error = null;
      _authUrl = null;
    });

    try {
      final api = ref.read(apiClientProvider);
      final resp = await api.startConnection(providerId: widget.providerId);
      setState(() => _authUrl = resp.authUrl);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _completeOAuth() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = ref.read(apiClientProvider);
      final code = _codeController.text.trim();
      final cid =
          await api.completeCallback(providerId: widget.providerId, code: code);

      ref.read(connectionProvider.notifier).state = AtsConnectionState(
        connectionId: cid,
        provider: AtsProviderModel(
          id: widget.providerId,
          name: widget.providerId,
          authType: 'oauth',
        ),
        connected: true,
      );

      await ref.read(jobsProvider.notifier).sync();
      await ref.read(candidatesProvider.notifier).sync();
      await ref.read(eventsProvider.notifier).refresh();

      if (mounted) context.go('/app');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _connectWithApiKey() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = ref.read(apiClientProvider);
      final key = _apiKeyController.text.trim();
      final cid = await api.connectWithApiKey(
        providerId: widget.providerId,
        apiKey: key,
      );

      ref.read(connectionProvider.notifier).state = AtsConnectionState(
        connectionId: cid,
        provider: AtsProviderModel(
          id: widget.providerId,
          name: widget.providerId,
          authType: 'api-token',
        ),
        connected: true,
      );

      await ref.read(jobsProvider.notifier).sync();
      await ref.read(candidatesProvider.notifier).sync();
      await ref.read(eventsProvider.notifier).refresh();

      if (mounted) context.go('/app');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final providersAsync = ref.watch(providersListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect ATS'),
      ),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            providersAsync.when(
              data: (list) {
                final provider = _providerFromList(list);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          provider?.name ?? widget.providerId,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          provider == null
                              ? 'Auth method: unknown'
                              : 'Auth method: ${provider.authType}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'We will store a secure connection ID and immediately sync jobs, candidates, and recent activity.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                );
              },
              error: (e, _) => Text('Provider error: $e'),
              loading: () => const Text('Loading provider info...'),
            ),
            const SizedBox(height: 16),
            Text(
              'Connection flow',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const FlowStepCard(
              step: '1',
              title: 'Authorize access',
              body: 'Open the mock consent screen and approve access to read job + candidate data.',
            ),
            const FlowStepCard(
              step: '2',
              title: 'Verify the callback code',
              body: 'Paste the code returned by the redirect to finalize the connection.',
            ),
            const FlowStepCard(
              step: '3',
              title: 'Start syncing',
              body: 'We pull ATS data and keep a live audit trail for stakeholders.',
            ),
            const SizedBox(height: 16),
            Text(
              'OAuth connection',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: _loading ? null : _startOAuth,
              child: Text(_loading ? 'Starting...' : 'Start OAuth'),
            ),
            if (_authUrl != null) ...[
              const SizedBox(height: 12),
              Text(
                'Open this URL, approve, then paste the code from the redirect URL:',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              SelectableText(_authUrl!, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              TextField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'Authorization code',
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _loading ? null : _completeOAuth,
                child: const Text('Complete OAuth'),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'API token connection',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Use this for providers that require token-based access (Recruitee, Teamtailor).',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _apiKeyController,
              decoration: const InputDecoration(
                labelText: 'API token',
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _loading ? null : _connectWithApiKey,
              child: const Text('Connect with token'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
