import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memorae/app/providers/app_providers.dart';
import 'package:memorae/core/constants/app_constants.dart';
import 'package:memorae/core/theme/app_theme.dart';

/// Root application widget for MEMORAE.
class MemoraeApp extends ConsumerWidget {
  const MemoraeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
