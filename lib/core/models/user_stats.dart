import 'mood_type.dart';

class UserStats {
  final int currentStreak;
  final int longestStreak;
  final int entriesThisWeek;
  final int entriesThisMonth;
  final int totalEntries;
  final int totalWords;
  final double averageWordsPerEntry;
  final Map<MoodType, int> moodDistribution;
  final Map<String, int> topTags;
  final Map<DateTime, int> writingActivityHeatmap;

  const UserStats({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.entriesThisWeek = 0,
    this.entriesThisMonth = 0,
    this.totalEntries = 0,
    this.totalWords = 0,
    this.averageWordsPerEntry = 0.0,
    this.moodDistribution = const {},
    this.topTags = const {},
    this.writingActivityHeatmap = const {},
  });
}
