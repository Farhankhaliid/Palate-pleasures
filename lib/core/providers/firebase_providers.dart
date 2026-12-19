import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/core/config/firebase_config.dart';

final firebaseBootstrapProvider = Provider<FirebaseBootstrapResult>(
  (ref) => const FirebaseBootstrapResult(
    isInitialized: false,
    usingEmulators: false,
    isPlaceholderConfig: true,
  ),
);

final firebaseAuthProvider = Provider<FirebaseAuth?>(
  (ref) => ref.watch(firebaseBootstrapProvider).isInitialized
      ? FirebaseAuth.instance
      : null,
);

final firestoreProvider = Provider<FirebaseFirestore?>(
  (ref) => ref.watch(firebaseBootstrapProvider).isInitialized
      ? FirebaseFirestore.instance
      : null,
);

final firebaseStorageProvider = Provider<FirebaseStorage?>(
  (ref) => ref.watch(firebaseBootstrapProvider).isInitialized
      ? FirebaseStorage.instance
      : null,
);

final firebaseFunctionsProvider = Provider<FirebaseFunctions?>(
  (ref) => ref.watch(firebaseBootstrapProvider).isInitialized
      ? FirebaseFunctions.instance
      : null,
);
