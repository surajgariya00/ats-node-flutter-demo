import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:ats_integration_demo/features/app_shell/app_shell.dart';
import 'package:ats_integration_demo/features/candidates/candidate_detail_screen.dart';
import 'package:ats_integration_demo/features/connect/connect_screen.dart';
import 'package:ats_integration_demo/features/jobs/job_detail_screen.dart';
import 'package:ats_integration_demo/features/onboarding/onboarding_screen.dart';
import 'package:ats_integration_demo/providers/connection_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final connected = ref.watch(connectionProvider.select((s) => s.connected));

  return GoRouter(
    initialLocation: connected ? '/app' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/connect/:providerId',
        builder: (context, state) =>
            ConnectScreen(providerId: state.pathParameters['providerId']!),
      ),
      GoRoute(
        path: '/app',
        builder: (context, state) => const AppShell(),
      ),
      GoRoute(
        path: '/job/:jobId',
        builder: (context, state) =>
            JobDetailScreen(jobId: state.pathParameters['jobId']!),
      ),
      GoRoute(
        path: '/candidate/:candidateId',
        builder: (context, state) => CandidateDetailScreen(
          candidateId: state.pathParameters['candidateId']!,
        ),
      ),
    ],
    redirect: (context, state) {
      final isOnboarding = state.matchedLocation == '/onboarding' ||
          state.matchedLocation.startsWith('/connect');

      if (!connected && !isOnboarding) return '/onboarding';
      if (connected && isOnboarding) return '/app';

      return null;
    },
  );
});
