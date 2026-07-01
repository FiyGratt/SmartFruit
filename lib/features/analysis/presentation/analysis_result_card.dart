import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/confidence_ring.dart';
import '../../../core/widgets/error_panel.dart';
import '../../../core/widgets/metric_tile.dart';
import '../../../core/widgets/status_badge.dart';
import '../domain/tomato_analysis.dart';

class AnalysisResultCard extends StatelessWidget {
  const AnalysisResultCard({super.key, required this.analysis, this.technical = true});

  final TomatoAnalysis analysis;
  final bool technical;

  Color get stageColor {
    final stage = analysis.maturityStage.toLowerCase();
    if (stage.contains('fully')) return AppColors.tomatoRed;
    if (stage.contains('half')) return AppColors.tomatoOrange;
    return AppColors.tomatoGreen;
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(
                      label: analysis.maturityStage,
                      icon: Icons.eco_rounded,
                      color: stageColor,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      analysis.summary,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              ConfidenceRing(confidence: analysis.confidence),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    analysis.recommendation,
                    style: const TextStyle(height: 1.4, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          if (analysis.warning != null) ...[
            const SizedBox(height: 12),
            ErrorPanel(message: analysis.warning!),
          ],
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.35,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            children: [
              MetricTile(
                label: 'Firmness estimate',
                value: '${analysis.estimatedFirmness.toStringAsFixed(2)} N',
                icon: Icons.compress_rounded,
              ),
              MetricTile(
                label: 'Lycopene estimate',
                value: '${analysis.estimatedLycopene.toStringAsFixed(1)} ug/g',
                icon: Icons.local_fire_department_outlined,
                color: AppColors.tomatoRed,
              ),
              MetricTile(
                label: 'Carotenoids',
                value: '${analysis.estimatedCarotenoids.toStringAsFixed(1)} ug/g',
                icon: Icons.palette_outlined,
                color: AppColors.tomatoOrange,
              ),
              MetricTile(
                label: 'Tomato area',
                value: '${(analysis.tomatoPixelRatio * 100).toStringAsFixed(1)}%',
                icon: Icons.center_focus_strong_rounded,
              ),
            ],
          ),
          if (technical) ...[
            const SizedBox(height: 14),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: const Text('Technical details', style: TextStyle(fontWeight: FontWeight.w900)),
              children: [
                _TechnicalRow(label: 'Mean RGB', value: '${analysis.meanRed.toStringAsFixed(0)}, ${analysis.meanGreen.toStringAsFixed(0)}, ${analysis.meanBlue.toStringAsFixed(0)}'),
                _TechnicalRow(label: 'Processing version', value: analysis.processingVersion),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TechnicalRow extends StatelessWidget {
  const _TechnicalRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textSecondary))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
