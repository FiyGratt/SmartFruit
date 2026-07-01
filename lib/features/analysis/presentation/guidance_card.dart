import 'package:flutter/material.dart';

class GuidanceCard extends StatelessWidget {
  const GuidanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Capture guide',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            SizedBox(height: 10),
            _GuideRow(icon: Icons.crop_square, text: 'Use a black background.'),
            _GuideRow(icon: Icons.wb_sunny_outlined, text: 'Use even lighting.'),
            _GuideRow(icon: Icons.center_focus_strong, text: 'Keep one tomato centered.'),
            _GuideRow(icon: Icons.block, text: 'Avoid shadows, blur, and clutter.'),
          ],
        ),
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF2E7D32)),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
