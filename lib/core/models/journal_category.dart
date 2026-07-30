import 'package:flutter/material.dart';

class JournalCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const JournalCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  static const List<JournalCategory> defaultCategories = [
    JournalCategory(
      id: 'daily',
      name: 'Daily Reflection',
      icon: Icons.wb_sunny_outlined,
      color: Color(0xFF6C5CE7),
    ),
    JournalCategory(
      id: 'gratitude',
      name: 'Gratitude',
      icon: Icons.favorite_border,
      color: Color(0xFFFD79A8),
    ),
    JournalCategory(
      id: 'dream',
      name: 'Dream Journal',
      icon: Icons.nightlight_round,
      color: Color(0xFFA29BFE),
    ),
    JournalCategory(
      id: 'travel',
      name: 'Travel Notes',
      icon: Icons.flight_takeoff,
      color: Color(0xFF00CEC9),
    ),
    JournalCategory(
      id: 'study',
      name: 'Study & Work',
      icon: Icons.school_outlined,
      color: Color(0xFF0984E3),
    ),
    JournalCategory(
      id: 'personal',
      name: 'Personal Growth',
      icon: Icons.person_outline,
      color: Color(0xFF00B894),
    ),
  ];

  static JournalCategory getById(String id) {
    return defaultCategories.firstWhere(
      (c) => c.id == id,
      orElse: () => defaultCategories.first,
    );
  }
}
