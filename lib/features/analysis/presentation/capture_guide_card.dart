import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';

class CaptureGuideCard extends StatelessWidget {
  const CaptureGuideCard({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tips = [
      (Icons.crop_square_rounded, 'Use a dark background.'),
      (Icons.wb_sunny_outlined, 'Use even lighting.'),
      (Icons.center_focus_strong_rounded, 'Keep one tomato centered.'),
      (Icons.block_rounded, 'Avoid shadows, blur, and clutter.'),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.tips_and_updates_outlined, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  compact ? 'Quick capture tips' : 'Capture guide',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...tips.take(compact ? 3 : tips.length).map(
                (tip) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Icon(tip.$1, size: 20, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(tip.$2)),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
