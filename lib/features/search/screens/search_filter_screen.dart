import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/journal_category.dart';
import '../../../core/models/mood_type.dart';
import '../../../providers/search_filter_providers.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/glass_card.dart';
import '../../focus_mode/screens/focus_editor_screen.dart';

class SearchFilterScreen extends ConsumerWidget {
  const SearchFilterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final results = ref.watch(filteredJournalEntriesProvider);

    final currentCategory = ref.watch(selectedCategoryFilterProvider);
    final currentMood = ref.watch(selectedMoodFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          onChanged: (val) {
            ref.read(searchQueryProvider.notifier).state = val;
          },
          decoration: const InputDecoration(
            hintText: 'Search title, content, or tags...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                // Category Filter Popup
                PopupMenuButton<String?>(
                  child: Chip(
                    label: Text(currentCategory == null
                        ? 'Category: All'
                        : 'Category: ${JournalCategory.getById(currentCategory).name}'),
                    avatar: const Icon(Icons.category_outlined, size: 16),
                  ),
                  onSelected: (catId) {
                    ref.read(selectedCategoryFilterProvider.notifier).state = catId;
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: null, child: Text('All Categories')),
                    ...JournalCategory.defaultCategories.map((c) {
                      return PopupMenuItem(value: c.id, child: Text(c.name));
                    }),
                  ],
                ),
                const SizedBox(width: 8),

                // Mood Filter Popup
                PopupMenuButton<MoodType?>(
                  child: Chip(
                    label: Text(currentMood == null
                        ? 'Mood: All'
                        : 'Mood: ${currentMood.emoji} ${currentMood.label}'),
                    avatar: const Icon(Icons.emoji_emotions_outlined, size: 16),
                  ),
                  onSelected: (mood) {
                    ref.read(selectedMoodFilterProvider.notifier).state = mood;
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: null, child: Text('All Moods')),
                    ...MoodType.values.map((m) {
                      return PopupMenuItem(value: m, child: Text('${m.emoji} ${m.label}'));
                    }),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),

          Expanded(
            child: results.isEmpty
                ? const EmptyStateWidget(
                    title: 'No Matching Entries',
                    message: 'Try adjusting your search query or filters.',
                    icon: Icons.search_off_rounded,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final entry = results[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: GlassCard(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => FocusEditorScreen(initialEntry: entry)),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(entry.mood.emoji, style: const TextStyle(fontSize: 20)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      entry.title.isEmpty ? 'Untitled Entry' : entry.title,
                                      style: theme.textTheme.titleMedium,
                                      maxLines: 1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                entry.content,
                                style: theme.textTheme.bodyMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
