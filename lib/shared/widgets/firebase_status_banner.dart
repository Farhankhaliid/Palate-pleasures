import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nakhla_store/app/theme/app_colors.dart';
import 'package:nakhla_store/app/theme/app_spacing.dart';
import 'package:nakhla_store/core/providers/firebase_providers.dart';

/// Displays an informative developer banner when Firebase credentials have not
/// yet been provisioned via `flutterfire configure` or Emulator flags.
class FirebaseStatusBanner extends ConsumerWidget {
  const FirebaseStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bootstrap = ref.watch(firebaseBootstrapProvider);
    if (bootstrap.isInitialized && !bootstrap.usingEmulators) {
      return const SizedBox.shrink();
    }

    final isEmulator = bootstrap.isInitialized && bootstrap.usingEmulators;
    return Container(
      width: double.infinity,
      color: isEmulator ? AppColors.infoTint : AppColors.warningTint,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isEmulator ? Icons.dns_outlined : Icons.info_outline,
            size: 16,
            color: isEmulator ? AppColors.info : AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              isEmulator
                  ? 'Connected to local Firebase Emulator Suite (Auth, Firestore, Storage, Functions).'
                  : 'Firebase live credentials not yet configured — run `flutterfire configure` or launch with `--dart-define=USE_FIREBASE_EMULATORS=true`.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isEmulator ? AppColors.info : AppColors.chocolateBrown,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
