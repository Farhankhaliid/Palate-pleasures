import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:nakhla_store/firebase_options.dart';

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({
    required this.isInitialized,
    required this.usingEmulators,
    required this.isPlaceholderConfig,
    this.errorMessage,
  });

  final bool isInitialized;
  final bool usingEmulators;
  final bool isPlaceholderConfig;
  final String? errorMessage;
}

abstract final class FirebaseConfig {
  static const bool useEmulators = bool.fromEnvironment(
    'USE_FIREBASE_EMULATORS',
    defaultValue: false,
  );
  static const String emulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
    defaultValue: 'localhost',
  );
  static const String recaptchaSiteKey = String.fromEnvironment(
    'RECAPTCHA_SITE_KEY',
    defaultValue: '',
  );

  static Future<FirebaseBootstrapResult> initialize() async {
    final isPlaceholder = DefaultFirebaseOptions.isPlaceholder;

    if (isPlaceholder && !useEmulators) {
      return const FirebaseBootstrapResult(
        isInitialized: false,
        usingEmulators: false,
        isPlaceholderConfig: true,
        errorMessage:
            'Firebase credentials are not configured yet. Run `flutterfire configure` or launch with `--dart-define=USE_FIREBASE_EMULATORS=true`.',
      );
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      if (useEmulators) {
        await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
        FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
        await FirebaseStorage.instance.useStorageEmulator(emulatorHost, 9199);
        FirebaseFunctions.instance.useFunctionsEmulator(emulatorHost, 5001);
      } else if (kIsWeb && recaptchaSiteKey.isNotEmpty) {
        await FirebaseAppCheck.instance.activate(
          providerWeb: ReCaptchaV3Provider(recaptchaSiteKey),
        );
      }

      return FirebaseBootstrapResult(
        isInitialized: true,
        usingEmulators: useEmulators,
        isPlaceholderConfig: isPlaceholder,
      );
    } catch (e) {
      return FirebaseBootstrapResult(
        isInitialized: false,
        usingEmulators: useEmulators,
        isPlaceholderConfig: isPlaceholder,
        errorMessage: e.toString(),
      );
    }
  }
}
