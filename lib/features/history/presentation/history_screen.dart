import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_panel.dart';
import '../../analysis/data/csv_export_service.dart';
import '../../analysis/domain/analysis_record.dart';
import '../../analysis/providers/analysis_providers.dart';
import '../../profile/domain/user_profile.dart';
import 'record_detail_screen.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _filter = 'All';
  bool _isExporting = false;

  Future<void> _export(List<AnalysisRecord> records) async {
    try {
      setState(() {
        _isExporting = true;
      });

      await CsvExportService().exportAndShare(records);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV file exported successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to export CSV: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(historyProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: historyAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, _) => const Padding(
          padding: EdgeInsets.all(20),
          child: ErrorPanel(
            message:
                'History could not be loaded. Please check your connection and Supabase policies.',
          ),
        ),
        data: (records) {
          final filters = ['All', 'Green', 'Half-ripe', 'Red-ripe'];

          final filtered = records.where((record) {
            if (_filter == 'All') return true;

            return record.maturityStage
                .toLowerCase()
                .contains(_filter.toLowerCase().replaceAll('-ripe', ''));
          }).toList();

          if (records.isEmpty) {
            return EmptyState(
              icon: Icons.history_rounded,
              title: 'No saved analyses',
              message: 'Capture or upload a tomato image to start your history.',
              action: FilledButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.camera_alt_rounded),
                label: const Text('Start from Analyze tab'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(historyProvider),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                OutlinedButton.icon(
                  onPressed: _isExporting ? null : () => _export(filtered),
                  icon: _isExporting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.ios_share_rounded),
                  label: Text(_isExporting ? 'Exporting...' : 'Export CSV'),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: filters
                        .map(
                          (filter) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(filter),
                              selected: _filter == filter,
                              onSelected: (_) {
                                setState(() {
                                  _filter = filter;
                                });
                              },
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 14),
                ...filtered.map(
                  (record) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HistoryCard(
                      record: record,
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RecordDetailScreen(record: record),
                          ),
                        );

                        ref.invalidate(historyProvider);
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.record,
    required this.onTap,
  });

  final AnalysisRecord record;
  final VoidCallback onTap;

  Color get stageColor {
    final stage = record.maturityStage.toLowerCase();

    if (stage.contains('fully')) return AppColors.tomatoRed;
    if (stage.contains('half')) return AppColors.tomatoOrange;

    return AppColors.tomatoGreen;
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: stageColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.eco_rounded,
              color: stageColor,
              size: 30,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        record.maturityStage,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                      ),
                    ),
                    Text(
                      '${record.confidence.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: stageColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  record.toAnalysis().recommendation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  DateFormat.yMMMd().add_jm().format(record.createdAt),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}