import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/analysis_record.dart';

class CsvExportService {
  String build(List<AnalysisRecord> records) {
    final rows = [
      [
        'date',
        'maturity_stage',
        'confidence',
        'mean_red',
        'mean_green',
        'mean_blue',
        'firmness_n',
        'lycopene_ug_g_fw',
        'carotenoids_ug_g_fw',
        'location',
        'note',
      ],
      ...records.map(
        (record) => [
          record.createdAt.toIso8601String(),
          record.maturityStage,
          record.confidence.toStringAsFixed(2),
          record.meanRed.toStringAsFixed(3),
          record.meanGreen.toStringAsFixed(3),
          record.meanBlue.toStringAsFixed(3),
          record.estimatedFirmness.toStringAsFixed(3),
          record.estimatedLycopene.toStringAsFixed(3),
          record.estimatedCarotenoids.toStringAsFixed(3),
          record.locationNote ?? '',
          record.userNote ?? '',
        ],
      ),
    ];

    return rows.map((row) => row.map(_escape).join(',')).join('\n');
  }

  Future<void> exportAndShare(List<AnalysisRecord> records) async {
    if (records.isEmpty) {
      throw Exception('No records available to export.');
    }

    final csvText = build(records);

    final tempDirectory = await getTemporaryDirectory();

    final timestamp = DateTime.now().millisecondsSinceEpoch;

    final file = File(
      '${tempDirectory.path}/smartfruit_history_$timestamp.csv',
    );

    await file.writeAsString(csvText);

    await SharePlus.instance.share(
      ShareParams(
        subject: 'SmartFruit analysis export',
        text: 'SmartFruit analysis CSV export',
        files: [
          XFile(
            file.path,
            mimeType: 'text/csv',
            name: 'smartfruit_history.csv',
          ),
        ],
      ),
    );
  }

  String _escape(String value) {
    final escaped = value.replaceAll('"', '""');

    return escaped.contains(RegExp(r'[,"\n]')) ? '"$escaped"' : escaped;
  }
}