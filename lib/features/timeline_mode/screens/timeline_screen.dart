import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../providers/journal_providers.dart';
import '../../../providers/search_filter_providers.dart';
import '../../../widgets/empty_state.dart';
import '../widgets/month_header.dart';
import '../widgets/timeline_card.dart';
import '../../focus_mode/screens/focus_editor_screen.dart';

class TimelineScreen extends ConsumerStatefulWidget {
  const TimelineScreen({super.key});

  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen> {
  bool _onlyFavorites = false;
  bool _onlyPinned = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var entries = ref.watch(filteredJournalEntriesProvider);

    if (_onlyFavorites) {
      entries = entries.where((e) => e.isFavorite).toList();
    }
    if (_onlyPinned) {
      entries = entries.where((e) => e.isPinned).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Timeline'),
        actions: [
          IconButton(
            icon: Icon(
              _onlyFavorites ? Icons.favorite : Icons.favorite_border,
              color: _onlyFavorites ? Colors.red : null,
            ),
            onPressed: () => setState(() => _onlyFavorites = !_onlyFavorites),
            tooltip: 'Filter Favorites',
          ),
          IconButton(
            icon: Icon(
              _onlyPinned ? Icons.push_pin : Icons.push_pin_outlined,
              color: _onlyPinned ? theme.primaryColor : null,
            ),
            onPressed: () => setState(() => _onlyPinned = !_onlyPinned),
            tooltip: 'Filter Pinned',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All Entries'),
                    selected: !_onlyFavorites && !_onlyPinned,
                    onSelected: (val) {
                      setState(() {
                        _onlyFavorites = false;
                        _onlyPinned = false;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Favorites ❤️'),
                    selected: _onlyFavorites,
                    onSelected: (val) {
                      setState(() => _onlyFavorites = val);
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Pinned 📌'),
                    selected: _onlyPinned,
                    onSelected: (val) {
                      setState(() => _onlyPinned = val);
                    },
                  ),
                ],
              ),
            ),
          ),

          // Main Timeline Stream
          Expanded(
            child: entries.isEmpty
                ? const EmptyStateWidget(
                    title: 'No Memories Yet',
                    message: 'Your timeline is waiting for your first story. Switch to Focus mode to write!',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final showMonthHeader = index == 0 ||
                          !DateFormatter.isSameDay(
                            entries[index - 1].createdAt,
                            entry.createdAt,
                          );

                      final monthYearStr = DateFormatter.formatMonthYear(entry.createdAt);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showMonthHeader) MonthHeader(title: monthYearStr),
                          TimelineCard(
                            entry: entry,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => FocusEditorScreen(initialEntry: entry),
                                ),
                              );
                            },
                            onToggleFavorite: () {
                              ref.read(journalListProvider.notifier).toggleFavorite(entry.id);
                            },
                            onTogglePin: () {
                              ref.read(journalListProvider.notifier).togglePin(entry.id);
                            },
                            onDelete: () {
                              ref.read(journalListProvider.notifier).deleteEntry(entry.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Entry moved to Recycle Bin')),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
