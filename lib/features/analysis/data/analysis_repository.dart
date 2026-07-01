import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/analysis_record.dart';
import '../domain/tomato_analysis.dart';

class AnalysisRepository {
  AnalysisRepository(this._client);

  final SupabaseClient _client;

  Future<void> saveAnalysis({
    required Uint8List bytes,
    required String originalName,
    required TomatoAnalysis analysis,
    required String note,
    required String location,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('No signed-in user');

    final extension = originalName.split('.').last.toLowerCase();
    final safeExtension = extension.length <= 5 ? extension : 'jpg';
    final imagePath = '${user.id}/${DateTime.now().millisecondsSinceEpoch}.$safeExtension';

    await _client.storage.from(imageBucket).uploadBinary(
          imagePath,
          bytes,
          fileOptions: FileOptions(
            contentType: safeExtension == 'png' ? 'image/png' : 'image/jpeg',
            upsert: false,
          ),
        );

    final imageUrl = _client.storage.from(imageBucket).getPublicUrl(imagePath);

    await _client.from(analysisRecordsTable).insert({
      'user_id': user.id,
      'image_url': imageUrl,
      'image_path': imagePath,
      'maturity_stage': analysis.maturityStage,
      'confidence': analysis.confidence,
      'mean_red': analysis.meanRed,
      'mean_green': analysis.meanGreen,
      'mean_blue': analysis.meanBlue,
      'tomato_pixel_ratio': analysis.tomatoPixelRatio,
      'estimated_firmness': analysis.estimatedFirmness,
      'estimated_lycopene': analysis.estimatedLycopene,
      'estimated_carotenoids': analysis.estimatedCarotenoids,
      'quality_warning': analysis.warning,
      'location_note': location.isEmpty ? null : location,
      'user_note': note.isEmpty ? null : note,
      'processing_version': analysis.processingVersion,
    });
  }

  Future<List<AnalysisRecord>> fetchHistory() async {
    final rows = await _client
        .from(analysisRecordsTable)
        .select()
        .order('created_at', ascending: false);

    return rows
        .map<AnalysisRecord>((row) => AnalysisRecord.fromMap(Map<String, dynamic>.from(row)))
        .toList();
  }

  Future<void> delete(AnalysisRecord record) async {
    await _client.from(analysisRecordsTable).delete().eq('id', record.id);
    await _client.storage.from(imageBucket).remove([record.imagePath]);
  }

  Future<String> signedImageUrl(String path) {
    return _client.storage.from(imageBucket).createSignedUrl(path, 3600);
  }
}
