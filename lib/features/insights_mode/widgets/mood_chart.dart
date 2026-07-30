import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/models/mood_type.dart';
import '../../../widgets/glass_card.dart';

class MoodChartWidget extends StatelessWidget {
  final Map<MoodType, int> moodDistribution;

  const MoodChartWidget({super.key, required this.moodDistribution});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = moodDistribution.values.fold(0, (sum, val) => sum + val);

    if (total == 0) {
      return GlassCard(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('No mood data available yet.', style: theme.textTheme.bodyMedium),
          ),
        ),
      );
    }

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Mood Breakdown', style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 35,
                sections: moodDistribution.entries.map((e) {
                  final percentage = ((e.value / total) * 100).toStringAsFixed(0);
                  return PieChartSectionData(
                    color: e.key.color,
                    value: e.value.toDouble(),
                    title: '${e.key.emoji} $percentage%',
                    radius: 50,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: moodDistribution.entries.map((e) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: e.key.color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 4),
                  Text('${e.key.label} (${e.value})', style: theme.textTheme.bodySmall),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
