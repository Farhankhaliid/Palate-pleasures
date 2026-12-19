import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:nakhla_store/app/app.dart';
import 'package:nakhla_store/core/config/firebase_config.dart';
import 'package:nakhla_store/core/providers/firebase_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  final bootstrapResult = await FirebaseConfig.initialize();

  runApp(
    ProviderScope(
      overrides: [firebaseBootstrapProvider.overrideWithValue(bootstrapResult)],
      child: const NakhlaApp(),
    ),
  );
}
