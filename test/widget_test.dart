import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nakhla_store/app/app.dart';
import 'package:nakhla_store/app/router/app_router.dart';
import 'package:nakhla_store/app/router/route_names.dart';
import 'package:nakhla_store/data/repositories/auth_repository.dart';
import 'package:nakhla_store/domain/models/user_profile.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({UserProfile? initialUser}) : _currentUser = initialUser;

  final StreamController<UserProfile?> _controller =
      StreamController<UserProfile?>.broadcast();
  UserProfile? _currentUser;

  @override
  Stream<UserProfile?> watchCurrentUser() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final user = UserProfile(
      uid: 'test-uid',
      email: email,
      displayName: 'Test User',
    );
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<UserProfile> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    final user = UserProfile(
      uid: 'new-uid',
      email: email,
      displayName: fullName,
      phone: phone,
    );
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    _currentUser = profile;
    _controller.add(profile);
    return profile;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('renders Nakhla & Co. storefront homepage on desktop viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
        child: const NakhlaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('NAKHLA & CO.'), findsWidgets);
    expect(
      find.text('Artisanal Chocolate Dates & Luxury Gifting.'),
      findsOneWidget,
    );
    expect(find.text('Shop Collection'), findsOneWidget);
    expect(find.text('Make Your Own Box'), findsWidgets);
  });

  testWidgets('redirects unauthenticated /admin access to /login', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const NakhlaApp()),
    );
    await tester.pumpAndSettle();

    container.read(appRouterProvider).go(RoutePaths.admin);
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('allows admin user to open /admin dashboard', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    const adminUser = UserProfile(
      uid: 'admin-1',
      email: 'admin@nakhlaandco.pk',
      displayName: 'Admin Owner',
      role: UserRole.admin,
    );

    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(initialUser: adminUser),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const NakhlaApp()),
    );
    await tester.pumpAndSettle();

    container.read(appRouterProvider).go(RoutePaths.admin);
    await tester.pumpAndSettle();

    expect(find.text('Nakhla & Co. Operations Console'), findsOneWidget);
  });
}
