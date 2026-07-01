import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/metric_tile.dart';
import '../../../core/widgets/section_header.dart';
import '../../analysis/providers/analysis_providers.dart';
import '../../analysis/presentation/capture_guide_card.dart';
import '../../profile/domain/user_profile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.profile, required this.onAnalyze});

  final UserProfile profile;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('SmartFruit')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(historyProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _HeroCard(profile: profile, onAnalyze: onAnalyze),
            const SizedBox(height: 18),
            history.when(
              loading: () => const _StatsSkeleton(),
              error: (_, _) => const SizedBox.shrink(),
              data: (records) {
                final latest = records.isNotEmpty ? records.first : null;
                final avgConfidence = records.isEmpty
                    ? 0.0
                    : records.map((e) => e.confidence).reduce((a, b) => a + b) / records.length;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Overview'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: MetricTile(
                            label: 'Saved analyses',
                            value: records.length.toString(),
                            icon: Icons.history_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: MetricTile(
                            label: 'Avg confidence',
                            value: records.isEmpty ? '—' : '${avgConfidence.toStringAsFixed(0)}%',
                            icon: Icons.verified_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    if (latest != null) ...[
                      const SectionHeader(title: 'Latest result'),
                      const SizedBox(height: 10),
                      AppCard(
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(Icons.eco_rounded, color: AppColors.primary),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    latest.maturityStage,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${latest.confidence.toStringAsFixed(0)}% confidence · ${latest.createdAt.day}/${latest.createdAt.month}/${latest.createdAt.year}',
                                    style: const TextStyle(color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ],
                );
              },
            ),
            const CaptureGuideCard(compact: true),
            const SizedBox(height: 18),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.science_outlined, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'SmartFruit estimates maturity and quality from RGB image features. Results are screening estimates, not certified laboratory measurements.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.profile, required this.onAnalyze});

  final UserProfile profile;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, ${profile.fullName}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            '${profile.role.label} account · Tomato quality assistant',
            style: const TextStyle(color: Colors.white70, height: 1.4),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onAnalyze,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDark,
            ),
            icon: const Icon(Icons.camera_alt_rounded),
            label: const Text('Start analysis'),
          ),
        ],
      ),
    );
  }
}

class _StatsSkeleton extends StatelessWidget {
  const _StatsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Row(
        children: [
          CircularProgressIndicator(),
          SizedBox(width: 14),
          Text('Loading overview...'),
        ],
      ),
    );
  }
}
