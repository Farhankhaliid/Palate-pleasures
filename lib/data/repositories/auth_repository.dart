import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/core/errors/app_exception.dart';
import 'package:nakhla_store/core/providers/firebase_providers.dart';
import 'package:nakhla_store/domain/models/user_profile.dart';

abstract interface class AuthRepository {
  Stream<UserProfile?> watchCurrentUser();

  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  });

  Future<UserProfile> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Future<UserProfile> updateProfile(UserProfile profile);
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._firestore);

  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;

  FirebaseAuth get _requireAuth {
    final auth = _auth;
    if (auth == null) throw const FirebaseNotConfiguredException();
    return auth;
  }

  FirebaseFirestore get _requireFirestore {
    final firestore = _firestore;
    if (firestore == null) throw const FirebaseNotConfiguredException();
    return firestore;
  }

  @override
  Stream<UserProfile?> watchCurrentUser() {
    final auth = _auth;
    final firestore = _firestore;
    if (auth == null || firestore == null) {
      return Stream<UserProfile?>.value(null);
    }

    return auth.authStateChanges().asyncExpand((firebaseUser) {
      if (firebaseUser == null) {
        return Stream<UserProfile?>.value(null);
      }

      return firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .snapshots()
          .map((doc) {
            if (doc.exists && doc.data() != null) {
              return UserProfile.fromMap(doc.data()!, firebaseUser.uid);
            }
            return UserProfile(
              uid: firebaseUser.uid,
              email: firebaseUser.email ?? '',
              displayName: firebaseUser.displayName ?? 'Customer',
            );
          });
    });
  }

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _requireAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Unable to complete sign-in.');
      }
      return _fetchOrCreateProfile(user);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseAuthError(e), code: e.code);
    }
  }

  @override
  Future<UserProfile> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      final credential = await _requireAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Account creation failed.');
      }

      await user.updateDisplayName(fullName.trim());

      final profile = UserProfile(
        uid: user.uid,
        email: email.trim(),
        displayName: fullName.trim(),
        phone: phone.trim(),
        whatsapp: phone.trim(),
        role: UserRole.customer,
      );

      await _requireFirestore
          .collection('users')
          .doc(user.uid)
          .set(profile.toFirestore(isCreate: true));

      return profile;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseAuthError(e), code: e.code);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _requireAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseAuthError(e), code: e.code);
    }
  }

  @override
  Future<void> signOut() async {
    final auth = _auth;
    if (auth != null) {
      await auth.signOut();
    }
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await _requireFirestore
        .collection('users')
        .doc(profile.uid)
        .set(profile.toFirestore(), SetOptions(merge: true));
    await _requireAuth.currentUser?.updateDisplayName(profile.displayName);
    return profile;
  }

  Future<UserProfile> _fetchOrCreateProfile(User user) async {
    final docRef = _requireFirestore.collection('users').doc(user.uid);
    final snapshot = await docRef.get();
    if (snapshot.exists && snapshot.data() != null) {
      return UserProfile.fromMap(snapshot.data()!, user.uid);
    }
    final profile = UserProfile(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'Customer',
    );
    await docRef.set(profile.toFirestore(isCreate: true));
    return profile;
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' || 'invalid-credential' =>
        'Invalid email or password. Please check your credentials.',
      'wrong-password' => 'Incorrect password. Please try again.',
      'email-already-in-use' =>
        'An account already exists for this email address.',
      'weak-password' => 'Please choose a stronger password (8+ characters).',
      'invalid-email' => 'The email address format is invalid.',
      'too-many-requests' =>
        'Too many attempts. Please wait a few minutes and try again.',
      _ => e.message ?? 'Authentication error occurred.',
    };
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository(
    ref.watch(firebaseAuthProvider),
    ref.watch(firestoreProvider),
  );
});
