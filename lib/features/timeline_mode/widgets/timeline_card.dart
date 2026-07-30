import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/models/journal_entry.dart';
import '../../../core/models/mood_type.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../widgets/glass_card.dart';
import '../../../widgets/mood_badge.dart';

class TimelineCard extends StatelessWidget {
  final JournalEntry entry;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  const TimelineCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onTogglePin,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Vertical Connector Timeline Column
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: entry.mood.color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: entry.mood.color.withAlpha(120),
                        blurRadius: 6,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: theme.dividerColor.withAlpha(40),
                  ),
                ),
              ],
            ),
          ),

          // Main Card Area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: GlassCard(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Mood, Pin, Date, Action Menu
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            MoodBadge(mood: entry.mood),
                            if (entry.isPinned) ...[
                              const SizedBox(width: 8),
                              Icon(Icons.push_pin, size: 16, color: theme.primaryColor),
                            ],
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              DateFormatter.formatTime(entry.createdAt),
                              style: theme.textTheme.bodySmall,
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, size: 18),
                              onSelected: (val) {
                                if (val == 'fav') onToggleFavorite();
                                if (val == 'pin') onTogglePin();
                                if (val == 'delete') onDelete();
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'fav',
                                  child: Row(
                                    children: [
                                      Icon(
                                        entry.isFavorite ? Icons.favorite : Icons.favorite_border,
                                        color: entry.isFavorite ? Colors.red : null,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(entry.isFavorite ? 'Unfavorite' : 'Favorite'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'pin',
                                  child: Row(
                                    children: [
                                      Icon(
                                        entry.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(entry.isPinned ? 'Unpin' : 'Pin Entry'),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete_outline, color: Colors.red, size: 18),
                                      SizedBox(width: 8),
                                      Text('Move to Bin', style: TextStyle(color: Colors.red)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Title
                    if (entry.title.isNotEmpty)
                      Text(
                        entry.title,
                        style: theme.textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                    const SizedBox(height: 6),

                    // Content Snippet
                    Text(
                      entry.content,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // Image Attachments Preview
                    if (entry.imagePaths.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 70,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: entry.imagePaths.length,
                          itemBuilder: (context, idx) {
                            return Container(
                              margin: const EdgeInsets.only(right: 8),
                              width: 70,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                image: DecorationImage(
                                  image: FileImage(File(entry.imagePaths[idx])),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    // Tags & Metadata Footer
                    if (entry.tags.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: entry.tags.map((tag) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '#$tag',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: theme.primaryColor,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
