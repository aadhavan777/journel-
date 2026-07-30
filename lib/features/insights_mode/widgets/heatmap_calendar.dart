import 'package:flutter/material.dart';
import '../../../widgets/glass_card.dart';

class HeatmapCalendarWidget extends StatelessWidget {
  final Map<DateTime, int> activityMap;

  const HeatmapCalendarWidget({super.key, required this.activityMap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();

    // Generate last 28 days
    final days = List.generate(28, (index) {
      return DateTime(now.year, now.month, now.day).subtract(Duration(days: 27 - index));
    });

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Activity Heatmap (Last 4 Weeks)', style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemCount: days.length,
            itemBuilder: (context, index) {
              final day = days[index];
              final dateKey = DateTime(day.year, day.month, day.day);
              final count = activityMap[dateKey] ?? 0;

              Color cellColor = theme.dividerColor.withAlpha(30);
              if (count >= 1) cellColor = theme.primaryColor.withAlpha(80);
              if (count >= 2) cellColor = theme.primaryColor.withAlpha(160);
              if (count >= 3) cellColor = theme.primaryColor;

              return Tooltip(
                message: '${day.day}/${day.month}: $count entries',
                child: Container(
                  decoration: BoxDecoration(
                    color: cellColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: count > 0 ? Colors.white : theme.textTheme.bodySmall?.color,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
