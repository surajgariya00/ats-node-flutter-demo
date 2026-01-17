import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ats_integration_demo/core/router.dart';
import 'package:ats_integration_demo/core/theme.dart';

class AtsDemoApp extends ConsumerWidget {
  const AtsDemoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'ATS Demo',
      routerConfig: router,
      theme: buildAppTheme(),
    );
  }
}
