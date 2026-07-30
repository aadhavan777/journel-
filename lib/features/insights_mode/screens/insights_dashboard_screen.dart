import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/constants.dart';
import '../../../providers/stats_providers.dart';
import '../../../widgets/glass_card.dart';
import '../widgets/heatmap_calendar.dart';
import '../widgets/mood_chart.dart';
import '../widgets/streak_card.dart';

class InsightsDashboardScreen extends ConsumerWidget {
  const InsightsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stats = ref.watch(userStatsProvider);

    final wordGoal = AppConstants.defaultWritingGoalWords;
    final progressRatio = (stats.totalWords / (wordGoal * 7)).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal Insights'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Streak Card
            StreakCard(
              currentStreak: stats.currentStreak,
              longestStreak: stats.longestStreak,
              totalWords: stats.totalWords,
              avgWords: stats.averageWordsPerEntry,
            ),
            const SizedBox(height: 16),

            // Weekly & Monthly Summary Cards Row
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('This Week', style: theme.textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Text(
                          '${stats.entriesThisWeek} entries',
                          style: theme.textTheme.headlineSmall?.copyWith(color: theme.primaryColor),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('This Month', style: theme.textTheme.bodySmall),
                        const SizedBox(height: 6),
                        Text(
                          '${stats.entriesThisMonth} entries',
                          style: theme.textTheme.headlineSmall?.copyWith(color: Colors.teal),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Weekly Writing Goal Progress
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Weekly Word Goal', style: theme.textTheme.titleMedium),
                      Text('${(progressRatio * 100).toStringAsFixed(0)}%', style: theme.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progressRatio,
                      minHeight: 10,
                      backgroundColor: theme.dividerColor.withAlpha(40),
                      valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${stats.totalWords} / ${wordGoal * 7} target words written',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Mood Pie Chart
            MoodChartWidget(moodDistribution: stats.moodDistribution),
            const SizedBox(height: 16),

            // Heatmap Calendar
            HeatmapCalendarWidget(activityMap: stats.writingActivityHeatmap),
            const SizedBox(height: 16),

            // Top Tags
            if (stats.topTags.isNotEmpty)
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Most Used Tags', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: stats.topTags.entries.map((e) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withAlpha(25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '#${e.key} (${e.value})',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: theme.primaryColor,
                            ),
                          ),
                        );
                      }).toList(),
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
