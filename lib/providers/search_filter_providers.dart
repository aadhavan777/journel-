import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/models/journal_entry.dart';
import '../core/models/mood_type.dart';
import 'journal_providers.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryFilterProvider = StateProvider<String?>((ref) => null);
final selectedMoodFilterProvider = StateProvider<MoodType?>((ref) => null);
final selectedTagFilterProvider = StateProvider<String?>((ref) => null);

final filteredJournalEntriesProvider = Provider<List<JournalEntry>>((ref) {
  final entries = ref.watch(journalListProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final category = ref.watch(selectedCategoryFilterProvider);
  final mood = ref.watch(selectedMoodFilterProvider);
  final tag = ref.watch(selectedTagFilterProvider);

  return entries.where((e) {
    if (query.isNotEmpty) {
      final inTitle = e.title.toLowerCase().contains(query);
      final inContent = e.content.toLowerCase().contains(query);
      final inTags = e.tags.any((t) => t.toLowerCase().contains(query));
      if (!inTitle && !inContent && !inTags) return false;
    }
    if (category != null && e.categoryId != category) {
      return false;
    }
    if (mood != null && e.mood != mood) {
      return false;
    }
    if (tag != null && !e.tags.contains(tag)) {
      return false;
    }
    return true;
  }).toList();
});
