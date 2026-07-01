import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/error_panel.dart';
import '../../../core/widgets/status_badge.dart';
import '../../profile/domain/user_profile.dart';
import '../data/image_analysis_service.dart';
import '../domain/tomato_analysis.dart';
import '../providers/analysis_providers.dart';
import 'analysis_result_card.dart';
import 'capture_guide_card.dart';

class AnalyzeScreen extends ConsumerStatefulWidget {
  const AnalyzeScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<AnalyzeScreen> createState() => _AnalyzeScreenState();
}

class _AnalyzeScreenState extends ConsumerState<AnalyzeScreen> {
  final _picker = ImagePicker();
  final _noteController = TextEditingController();
  final _locationController = TextEditingController();

  XFile? _image;
  Uint8List? _bytes;
  TomatoAnalysis? _analysis;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _noteController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    HapticFeedback.selectionClick();
    final image = await _picker.pickImage(source: source, imageQuality: 92, maxWidth: 1800);
    if (image == null) return;

    final bytes = await image.readAsBytes();
    setState(() {
      _image = image;
      _bytes = bytes;
      _analysis = null;
      _error = null;
    });
  }

  Future<void> _analyze() async {
    final bytes = _bytes;
    if (bytes == null) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await Future<void>.delayed(const Duration(milliseconds: 550));
      final result = ref.read(imageAnalysisServiceProvider).analyze(bytes);
      HapticFeedback.mediumImpact();
      setState(() => _analysis = result);
    } on ImageRejectedException catch (error) {
      setState(() => _error = error.message);
    } catch (_) {
      setState(() => _error = 'Image could not be analyzed. Try another photo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final bytes = _bytes;
    final image = _image;
    final analysis = _analysis;
    if (bytes == null || image == null || analysis == null) return;

    setState(() => _busy = true);
    try {
      await ref.read(analysisRepositoryProvider).saveAnalysis(
            bytes: bytes,
            originalName: image.name,
            analysis: analysis,
            note: _noteController.text.trim(),
            location: _locationController.text.trim(),
          );
      ref.invalidate(historyProvider);
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Analysis saved to history')),
      );
      setState(() {
        _image = null;
        _bytes = null;
        _analysis = null;
        _noteController.clear();
        _locationController.clear();
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    final hasImage = bytes != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Analyze')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _StepHeader(hasImage: hasImage, hasResult: _analysis != null),
          const SizedBox(height: 14),
          const CaptureGuideCard(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
          if (hasImage) ...[
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.memory(bytes, fit: BoxFit.cover),
                  ),
                  const SizedBox(height: 14),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StatusBadge(label: 'Image selected', icon: Icons.check_circle_outline),
                      StatusBadge(label: 'Check lighting', icon: Icons.wb_sunny_outlined, color: AppColors.warning),
                      StatusBadge(label: 'Dark background preferred', icon: Icons.crop_square_rounded),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'Location note (optional)',
                      prefixIcon: Icon(Icons.place_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'User note (optional)',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _busy ? null : () => setState(() {
                            _image = null;
                            _bytes = null;
                            _analysis = null;
                            _error = null;
                          }),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Retake'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _busy ? null : _analyze,
                          icon: _busy
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.analytics_outlined),
                          label: Text(_busy ? 'Analyzing' : 'Process'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            ErrorPanel(message: _error!),
          ],
          if (_analysis != null) ...[
            const SizedBox(height: 16),
            AnalysisResultCard(analysis: _analysis!),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.cloud_upload_outlined),
              label: const Text('Save analysis'),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.hasImage, required this.hasResult});

  final bool hasImage;
  final bool hasResult;

  @override
  Widget build(BuildContext context) {
    final step = hasResult ? 'Step 4 of 4' : hasImage ? 'Step 2 of 4' : 'Step 1 of 4';
    final title = hasResult ? 'Review result' : hasImage ? 'Check and process image' : 'Capture tomato image';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const Icon(Icons.eco_rounded, color: Colors.white, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(step, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
