import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../analysis/domain/analysis_record.dart';
import '../../analysis/providers/analysis_providers.dart';
import '../../analysis/presentation/analysis_result_card.dart';

class RecordDetailScreen extends ConsumerWidget {
  const RecordDetailScreen({super.key, required this.record});

  final AnalysisRecord record;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete analysis?'),
        content: const Text('This will remove the saved record and uploaded image.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );

    if (confirmed != true) return;
    await ref.read(analysisRepositoryProvider).delete(record);
    ref.invalidate(historyProvider);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis detail'),
        actions: [
          IconButton(
            onPressed: () => _delete(context, ref),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _SignedImage(path: record.imagePath),
          const SizedBox(height: 16),
          AnalysisResultCard(analysis: record.toAnalysis()),
          if (record.locationNote?.isNotEmpty == true) ...[
            const SizedBox(height: 16),
            AppCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.place_outlined, color: AppColors.primary),
                title: const Text('Location'),
                subtitle: Text(record.locationNote!),
              ),
            ),
          ],
          if (record.userNote?.isNotEmpty == true) ...[
            const SizedBox(height: 16),
            AppCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notes_outlined, color: AppColors.primary),
                title: const Text('Note'),
                subtitle: Text(record.userNote!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SignedImage extends ConsumerWidget {
  const _SignedImage({required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<String>(
      future: ref.read(analysisRepositoryProvider).signedImageUrl(path),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const AspectRatio(
            aspectRatio: 4 / 3,
            child: AppCard(child: Center(child: CircularProgressIndicator())),
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.network(snapshot.data!, fit: BoxFit.cover),
        );
      },
    );
  }
}
