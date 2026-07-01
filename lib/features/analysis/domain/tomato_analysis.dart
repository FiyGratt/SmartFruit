class TomatoAnalysis {
  const TomatoAnalysis({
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
    required this.processingVersion,
  });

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
  final String processingVersion;

  String get recommendation {
    final stage = maturityStage.toLowerCase();
    if (stage.contains('green')) {
      return 'Suitable for storage and transport. Allow more time to ripen before consumption.';
    }
    if (stage.contains('half')) {
      return 'Suitable for short-term storage and near-market sale. Monitor ripening within the next few days.';
    }
    return 'Suitable for immediate consumption or processing. Shorter shelf life is expected.';
  }

  String get summary {
    return 'This tomato is likely at the $maturityStage stage based on RGB image features.';
  }
}
