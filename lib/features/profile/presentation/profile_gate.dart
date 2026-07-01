import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/error_panel.dart';
import '../../../core/widgets/loading_screen.dart';
import '../../shell/presentation/main_shell.dart';
import '../providers/profile_providers.dart';
import 'profile_setup_screen.dart';

class ProfileGate extends ConsumerWidget {
  const ProfileGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(currentProfileProvider);

    return profileAsync.when(
      loading: () => const LoadingScreen(message: 'Loading profile'),
      error: (error, _) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ErrorPanel(
                message: 'Profile could not be loaded. Please check Supabase table grants and RLS policies.',
              ),
            ),
          ),
        ),
      ),
      data: (profile) {
        if (profile == null) {
          return ProfileSetupScreen(
            onSaved: () => ref.invalidate(currentProfileProvider),
          );
        }
        return MainShell(profile: profile);
      },
    );
  }
}
