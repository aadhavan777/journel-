import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/mood_type.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../providers/journal_providers.dart';
import '../../../widgets/glass_card.dart';
import '../../focus_mode/screens/focus_editor_screen.dart';

class CalendarViewScreen extends ConsumerStatefulWidget {
  const CalendarViewScreen({super.key});

  @override
  ConsumerState<CalendarViewScreen> createState() => _CalendarViewScreenState();
}

class _CalendarViewScreenState extends ConsumerState<CalendarViewScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allEntries = ref.watch(journalListProvider);

    final entriesForDate = allEntries.where((e) {
      return DateFormatter.isSameDay(e.createdAt, _selectedDate);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar View')),
      body: Column(
        children: [
          // Date Picker Calendar Widget Header
          CalendarDatePicker(
            initialDate: _selectedDate,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            onDateChanged: (date) {
              setState(() => _selectedDate = date);
            },
          ),
          const Divider(),

          // Entries on Selected Date
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              children: [
                Text(
                  'Entries on ${DateFormatter.formatShortDate(_selectedDate)}',
                  style: theme.textTheme.titleMedium,
                ),
                const Spacer(),
                Text('${entriesForDate.length} entries', style: theme.textTheme.bodySmall),
              ],
            ),
          ),

          Expanded(
            child: entriesForDate.isEmpty
                ? Center(
                    child: Text('No journal entries written on this day.', style: theme.textTheme.bodyMedium),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    itemCount: entriesForDate.length,
                    itemBuilder: (context, index) {
                      final entry = entriesForDate[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: GlassCard(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => FocusEditorScreen(initialEntry: entry)),
                            );
                          },
                          child: Row(
                            children: [
                              Text(entry.mood.emoji, style: const TextStyle(fontSize: 24)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.title.isEmpty ? 'Untitled Entry' : entry.title,
                                      style: theme.textTheme.titleMedium,
                                      maxLines: 1,
                                    ),
                                    Text(
                                      entry.content,
                                      style: theme.textTheme.bodyMedium,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right, color: theme.disabledColor),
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
