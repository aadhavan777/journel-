import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/models/mood_type.dart';
import '../core/models/user_stats.dart';
import 'journal_providers.dart';

final userStatsProvider = Provider<UserStats>((ref) {
  final entries = ref.watch(journalListProvider);
  if (entries.isEmpty) return const UserStats();

  int totalWords = 0;
  final Map<MoodType, int> moodMap = {};
  final Map<String, int> tagMap = {};
  final Map<DateTime, int> heatmap = {};

  for (final e in entries) {
    totalWords += e.wordCount;
    moodMap[e.mood] = (moodMap[e.mood] ?? 0) + 1;

    for (final tag in e.tags) {
      if (tag.isNotEmpty) {
        tagMap[tag] = (tagMap[tag] ?? 0) + 1;
      }
    }

    final dateKey = DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day);
    heatmap[dateKey] = (heatmap[dateKey] ?? 0) + 1;
  }

  final now = DateTime.now();
  final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
  final startOfWeekDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);

  final entriesThisWeek = entries
      .where((e) => e.createdAt.isAfter(startOfWeekDate.subtract(const Duration(seconds: 1))))
      .length;

  final startOfMonth = DateTime(now.year, now.month, 1);
  final entriesThisMonth = entries
      .where((e) => e.createdAt.isAfter(startOfMonth.subtract(const Duration(seconds: 1))))
      .length;

  // Streak calculation
  final sortedDates = heatmap.keys.toList()..sort((a, b) => b.compareTo(a));
  int currentStreak = 0;
  int longestStreak = 0;
  int tempStreak = 0;

  DateTime checkDate = DateTime(now.year, now.month, now.day);
  if (!heatmap.containsKey(checkDate)) {
    checkDate = checkDate.subtract(const Duration(days: 1));
  }

  while (heatmap.containsKey(checkDate)) {
    currentStreak++;
    checkDate = checkDate.subtract(const Duration(days: 1));
  }

  // Longest streak
  if (sortedDates.isNotEmpty) {
    tempStreak = 1;
    longestStreak = 1;
    for (int i = 0; i < sortedDates.length - 1; i++) {
      final diff = sortedDates[i].difference(sortedDates[i + 1]).inDays;
      if (diff == 1) {
        tempStreak++;
        if (tempStreak > longestStreak) longestStreak = tempStreak;
      } else {
        tempStreak = 1;
      }
    }
  }

  return UserStats(
    currentStreak: currentStreak,
    longestStreak: longestStreak > currentStreak ? longestStreak : currentStreak,
    entriesThisWeek: entriesThisWeek,
    entriesThisMonth: entriesThisMonth,
    totalEntries: entries.length,
    totalWords: totalWords,
    averageWordsPerEntry: entries.isNotEmpty ? totalWords / entries.length : 0.0,
    moodDistribution: moodMap,
    topTags: tagMap,
    writingActivityHeatmap: heatmap,
  );
});
