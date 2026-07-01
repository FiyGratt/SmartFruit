import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/supabase_provider.dart';
import '../data/analysis_repository.dart';
import '../data/image_analysis_service.dart';
import '../domain/analysis_record.dart';

final imageAnalysisServiceProvider = Provider<ImageAnalysisService>((ref) {
  return ImageAnalysisService();
});

final analysisRepositoryProvider = Provider<AnalysisRepository>((ref) {
  return AnalysisRepository(ref.watch(supabaseProvider));
});

final historyProvider = FutureProvider<List<AnalysisRecord>>((ref) async {
  return ref.watch(analysisRepositoryProvider).fetchHistory();
});
