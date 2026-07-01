import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/supabase_provider.dart';
import '../../../core/widgets/loading_screen.dart';
import '../../profile/presentation/profile_gate.dart';
import '../providers/auth_provider.dart';
import 'auth_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final session = ref.watch(supabaseProvider).auth.currentSession;

    return authState.when(
      loading: () {
        if (session != null) return const ProfileGate();
        return const LoadingScreen(message: 'Checking account');
      },
      error: (_, _) => const AuthScreen(),
      data: (_) {
        final currentSession = ref.read(supabaseProvider).auth.currentSession;
        if (currentSession == null) return const AuthScreen();
        return const ProfileGate();
      },
    );
  }
}
