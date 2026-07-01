import 'dart:math';

import '../domain/tomato_analysis.dart';

class PredictionService {
  TomatoAnalysis predict({
    required double meanRed,
    required double meanGreen,
    required double meanBlue,
    required double tomatoPixelRatio,
    required String? warning,
  }) {
    final redDominance = meanRed - meanGreen;
    final maturityIndex = ((220 - meanGreen) / (220 - 85)).clamp(0.0, 1.0);
    late final String stage;

    if (meanGreen >= 185 && redDominance < 30) {
      stage = 'Green mature';
    } else if (meanGreen >= 125) {
      stage = 'Half-ripe';
    } else {
      stage = 'Fully red-ripe';
    }

    final distanceFromBoundary = min(
      (meanGreen - 125).abs(),
      (meanGreen - 185).abs(),
    );
    final confidence = (62 + min(distanceFromBoundary, 45) * 0.8).clamp(62, 96).toDouble();

    return TomatoAnalysis(
      maturityStage: stage,
      confidence: confidence,
      meanRed: meanRed,
      meanGreen: meanGreen,
      meanBlue: meanBlue,
      tomatoPixelRatio: tomatoPixelRatio,
      estimatedFirmness: _lerp(10.7, 7.4, maturityIndex),
      estimatedLycopene: _lerp(19.5, 175.5, maturityIndex),
      estimatedCarotenoids: _lerp(25, 225, maturityIndex),
      warning: warning,
      processingVersion: 'rgb-rules-v1',
    );
  }

  double _lerp(double start, double end, double t) => start + (end - start) * t;
}
