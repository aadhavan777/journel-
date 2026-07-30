import 'package:flutter/material.dart';

enum MoodType {
  happy,
  calm,
  reflective,
  energetic,
  anxious,
  sad,
}

extension MoodTypeExtension on MoodType {
  String get label {
    switch (this) {
      case MoodType.happy:
        return 'Joyful';
      case MoodType.calm:
        return 'Peaceful';
      case MoodType.reflective:
        return 'Thoughtful';
      case MoodType.energetic:
        return 'Inspired';
      case MoodType.anxious:
        return 'Restless';
      case MoodType.sad:
        return 'Melancholy';
    }
  }

  String get emoji {
    switch (this) {
      case MoodType.happy:
        return '😊';
      case MoodType.calm:
        return '😌';
      case MoodType.reflective:
        return '🤔';
      case MoodType.energetic:
        return '⚡';
      case MoodType.anxious:
        return '🌧️';
      case MoodType.sad:
        return '🥺';
    }
  }

  Color get color {
    switch (this) {
      case MoodType.happy:
        return const Color(0xFFFFB703);
      case MoodType.calm:
        return const Color(0xFF2A9D8F);
      case MoodType.reflective:
        return const Color(0xFF8E9AAF);
      case MoodType.energetic:
        return const Color(0xFFFB8500);
      case MoodType.anxious:
        return const Color(0xFF457B9D);
      case MoodType.sad:
        return const Color(0xFFE63946);
    }
  }
}
