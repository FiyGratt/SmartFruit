import '../../analysis/domain/tomato_analysis.dart';

class AnalysisRecord {
  const AnalysisRecord({
    required this.id,
    required this.imageUrl,
    required this.imagePath,
    required this.maturityStage,
    required this.confidence,
    required this.meanRed,
    required this.meanGreen,
    required this.meanBlue,
    required this.tomatoPixelRatio,
    required this.estimatedFirmness,
    required this.estimatedLycopene,
    required this.estimatedCarotenoids,
    required this.warning,
    required this.locationNote,
    required this.userNote,
    required this.processingVersion,
    required this.createdAt,
  });

  final String id;
  final String imageUrl;
  final String imagePath;
  final String maturityStage;
  final double confidence;
  final double meanRed;
  final double meanGreen;
  final double meanBlue;
  final double tomatoPixelRatio;
  final double estimatedFirmness;
  final double estimatedLycopene;
  final double estimatedCarotenoids;
  final String? warning;
  final String? locationNote;
  final String? userNote;
  final String processingVersion;
  final DateTime createdAt;

  factory AnalysisRecord.fromMap(Map<String, dynamic> map) {
    double number(String key) => (map[key] as num?)?.toDouble() ?? 0;

    return AnalysisRecord(
      id: map['id'] as String,
      imageUrl: map['image_url'] as String,
      imagePath: map['image_path'] as String,
      maturityStage: map['maturity_stage'] as String,
      confidence: number('confidence'),
      meanRed: number('mean_red'),
      meanGreen: number('mean_green'),
      meanBlue: number('mean_blue'),
      tomatoPixelRatio: number('tomato_pixel_ratio'),
      estimatedFirmness: number('estimated_firmness'),
      estimatedLycopene: number('estimated_lycopene'),
      estimatedCarotenoids: number('estimated_carotenoids'),
      warning: map['quality_warning'] as String?,
      locationNote: map['location_note'] as String?,
      userNote: map['user_note'] as String?,
      processingVersion: map['processing_version'] as String? ?? 'rgb-rules-v1',
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
    );
  }

  TomatoAnalysis toAnalysis() => TomatoAnalysis(
        maturityStage: maturityStage,
        confidence: confidence,
        meanRed: meanRed,
        meanGreen: meanGreen,
        meanBlue: meanBlue,
        tomatoPixelRatio: tomatoPixelRatio,
        estimatedFirmness: estimatedFirmness,
        estimatedLycopene: estimatedLycopene,
        estimatedCarotenoids: estimatedCarotenoids,
        warning: warning,
        processingVersion: processingVersion,
      );
}
