import 'package:flutter/material.dart';
import '../core/models/mood_type.dart';

class MoodBadge extends StatelessWidget {
  final MoodType mood;
  final bool showLabel;

  const MoodBadge({
    super.key,
    required this.mood,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: mood.color.withAlpha(30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mood.color.withAlpha(80), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            mood.emoji,
            style: const TextStyle(fontSize: 14),
          ),
          if (showLabel) ...[
            const SizedBox(width: 6),
            Text(
              mood.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: mood.color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
