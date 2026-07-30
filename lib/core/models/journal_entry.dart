import 'mood_type.dart';

class JournalEntry {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final MoodType mood;
  final String categoryId;
  final List<String> tags;
  final List<String> imagePaths;
  final String? audioPath;
  final bool isFavorite;
  final bool isPinned;
  final bool isArchived;
  final bool isDeleted;
  final DateTime? deletedAt;
  final int readingTimeMinutes;
  final int wordCount;

  const JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    required this.mood,
    required this.categoryId,
    required this.tags,
    required this.imagePaths,
    this.audioPath,
    this.isFavorite = false,
    this.isPinned = false,
    this.isArchived = false,
    this.isDeleted = false,
    this.deletedAt,
    this.readingTimeMinutes = 1,
    this.wordCount = 0,
  });

  JournalEntry copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    MoodType? mood,
    String? categoryId,
    List<String>? tags,
    List<String>? imagePaths,
    String? audioPath,
    bool? isFavorite,
    bool? isPinned,
    bool? isArchived,
    bool? isDeleted,
    DateTime? deletedAt,
    int? readingTimeMinutes,
    int? wordCount,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      mood: mood ?? this.mood,
      categoryId: categoryId ?? this.categoryId,
      tags: tags ?? this.tags,
      imagePaths: imagePaths ?? this.imagePaths,
      audioPath: audioPath ?? this.audioPath,
      isFavorite: isFavorite ?? this.isFavorite,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      readingTimeMinutes: readingTimeMinutes ?? this.readingTimeMinutes,
      wordCount: wordCount ?? this.wordCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'mood': mood.index,
      'categoryId': categoryId,
      'tags': tags,
      'imagePaths': imagePaths,
      'audioPath': audioPath,
      'isFavorite': isFavorite,
      'isPinned': isPinned,
      'isArchived': isArchived,
      'isDeleted': isDeleted,
      'deletedAt': deletedAt?.toIso8601String(),
      'readingTimeMinutes': readingTimeMinutes,
      'wordCount': wordCount,
    };
  }

  factory JournalEntry.fromMap(Map<dynamic, dynamic> map) {
    return JournalEntry(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      mood: MoodType.values[(map['mood'] as int? ?? 0).clamp(0, MoodType.values.length - 1)],
      categoryId: map['categoryId'] as String? ?? 'daily',
      tags: List<String>.from(map['tags'] ?? []),
      imagePaths: List<String>.from(map['imagePaths'] ?? []),
      audioPath: map['audioPath'] as String?,
      isFavorite: map['isFavorite'] as bool? ?? false,
      isPinned: map['isPinned'] as bool? ?? false,
      isArchived: map['isArchived'] as bool? ?? false,
      isDeleted: map['isDeleted'] as bool? ?? false,
      deletedAt: map['deletedAt'] != null ? DateTime.parse(map['deletedAt'] as String) : null,
      readingTimeMinutes: map['readingTimeMinutes'] as int? ?? 1,
      wordCount: map['wordCount'] as int? ?? 0,
    );
  }
}
