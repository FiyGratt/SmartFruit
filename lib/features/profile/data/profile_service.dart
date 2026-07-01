import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../auth/domain/user_role.dart';
import '../domain/user_profile.dart';

class ProfileService {
  ProfileService(this._client);

  final SupabaseClient _client;

  Future<UserProfile?> fetchCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final response = await _client
        .from(profilesTable)
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) return null;
    return UserProfile.fromMap(Map<String, dynamic>.from(response));
  }

  Future<void> upsertProfile({
    required String fullName,
    required UserRole role,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return;

    await _client.from(profilesTable).upsert({
      'id': user.id,
      'full_name': fullName,
      'role': role.value,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}
