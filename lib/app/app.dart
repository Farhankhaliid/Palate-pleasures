import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/app/router/app_router.dart';
import 'package:nakhla_store/app/theme/app_theme.dart';
import 'package:nakhla_store/core/constants/app_constants.dart';

class NakhlaApp extends ConsumerWidget {
  const NakhlaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: '${AppConstants.brandName} — ${AppConstants.brandTagline}',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
