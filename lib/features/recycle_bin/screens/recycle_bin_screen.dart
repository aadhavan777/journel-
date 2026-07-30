import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/journal_providers.dart';
import '../../../widgets/empty_state.dart';
import '../../../widgets/glass_card.dart';

class RecycleBinScreen extends ConsumerWidget {
  const RecycleBinScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final binEntries = ref.watch(recycleBinEntriesProvider);
    final repo = ref.watch(journalRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recycle Bin'),
        actions: [
          if (binEntries.isNotEmpty)
            TextButton(
              onPressed: () async {
                await repo.clearRecycleBin();
                ref.read(journalListProvider.notifier).refresh();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Recycle bin cleared.')),
                  );
                }
              },
              child: const Text('Empty Bin', style: TextStyle(color: Colors.red)),
            ),
        ],
      ),
      body: binEntries.isEmpty
          ? const EmptyStateWidget(
              title: 'Recycle Bin Empty',
              message: 'Deleted journal entries will appear here for 30 days before permanent deletion.',
              icon: Icons.delete_outline,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: binEntries.length,
              itemBuilder: (context, index) {
                final entry = binEntries[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: GlassCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.title.isEmpty ? 'Untitled Entry' : entry.title,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.content,
                                style: theme.textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.restore_from_trash, color: Colors.green),
                          tooltip: 'Restore Entry',
                          onPressed: () async {
                            await repo.restoreEntry(entry.id);
                            ref.read(journalListProvider.notifier).refresh();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Entry restored to journal!')),
                              );
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_forever, color: Colors.red),
                          tooltip: 'Delete Permanently',
                          onPressed: () async {
                            await repo.permanentlyDeleteEntry(entry.id);
                            ref.read(journalListProvider.notifier).refresh();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
