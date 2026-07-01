import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/supabase_provider.dart';
import '../data/profile_service.dart';
import '../domain/user_profile.dart';

final profileServiceProvider = Provider<ProfileService>((ref) {
  return ProfileService(ref.watch(supabaseProvider));
});

final currentProfileProvider = FutureProvider<UserProfile?>((ref) async {
  return ref.watch(profileServiceProvider).fetchCurrentProfile();
});
