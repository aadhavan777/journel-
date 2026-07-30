import 'package:flutter/material.dart';

class JournalTemplate {
  final String title;
  final String categoryId;
  final String templateContent;
  final IconData icon;

  const JournalTemplate({
    required this.title,
    required this.categoryId,
    required this.templateContent,
    required this.icon,
  });

  static const List<JournalTemplate> templates = [
    JournalTemplate(
      title: 'Daily Reflection',
      categoryId: 'daily',
      icon: Icons.wb_sunny_outlined,
      templateContent: '''## Today's Highlights
- 

## Challenges & Lessons
- 

## What I'm Looking Forward To Tomorrow
- ''',
    ),
    JournalTemplate(
      title: 'Gratitude Journal',
      categoryId: 'gratitude',
      icon: Icons.favorite_border,
      templateContent: '''## 3 Things I Am Grateful For Today
1. 
2. 
3. 

## Someone Who Made My Day Better
- 

## A Small Moment of Joy
- ''',
    ),
    JournalTemplate(
      title: 'Dream Journal',
      categoryId: 'dream',
      icon: Icons.nightlight_round,
      templateContent: '''## Dream Summary
- 

## Key Symbols & Emotions
- 

## Possible Interpretations
- ''',
    ),
    JournalTemplate(
      title: 'Travel Journal',
      categoryId: 'travel',
      icon: Icons.flight_takeoff,
      templateContent: '''## Location & Weather
- 

## Best Places Visited
- 

## Delicious Foods Tried
- 

## Favorite Memory Today
- ''',
    ),
  ];
}

class JournalTemplateSelector extends StatelessWidget {
  final ValueChanged<JournalTemplate> onSelect;

  const JournalTemplateSelector({super.key, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<JournalTemplate>(
      icon: const Icon(Icons.description_outlined),
      tooltip: 'Apply Template',
      onSelected: onSelect,
      itemBuilder: (context) {
        return JournalTemplate.templates.map((template) {
          return PopupMenuItem<JournalTemplate>(
            value: template,
            child: Row(
              children: [
                Icon(template.icon, size: 20),
                const SizedBox(width: 12),
                Text(template.title),
              ],
            ),
          );
        }).toList();
      },
    );
  }
}
