import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../config/constants.dart';
import '../models/journal_entry.dart';

class StorageService {
  late Box _journalBox;
  late Box _settingsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _journalBox = await Hive.openBox(AppConstants.journalBoxName);
    _settingsBox = await Hive.openBox(AppConstants.settingsBoxName);
  }

  // --- JOURNAL ENTRIES CRUD ---

  List<JournalEntry> getActiveEntries() {
    return _journalBox.values
        .map((e) => JournalEntry.fromMap(Map<dynamic, dynamic>.from(e)))
        .where((e) => !e.isDeleted && !e.isArchived)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<JournalEntry> getFavoriteEntries() {
    return getActiveEntries().where((e) => e.isFavorite).toList();
  }

  List<JournalEntry> getPinnedEntries() {
    return getActiveEntries().where((e) => e.isPinned).toList();
  }

  List<JournalEntry> getArchivedEntries() {
    return _journalBox.values
        .map((e) => JournalEntry.fromMap(Map<dynamic, dynamic>.from(e)))
        .where((e) => !e.isDeleted && e.isArchived)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<JournalEntry> getRecycleBinEntries() {
    return _journalBox.values
        .map((e) => JournalEntry.fromMap(Map<dynamic, dynamic>.from(e)))
        .where((e) => e.isDeleted)
        .toList()
      ..sort((a, b) => (b.deletedAt ?? b.updatedAt).compareTo(a.deletedAt ?? a.updatedAt));
  }

  JournalEntry? getEntryById(String id) {
    final raw = _journalBox.get(id);
    if (raw == null) return null;
    return JournalEntry.fromMap(Map<dynamic, dynamic>.from(raw));
  }

  Future<void> saveEntry(JournalEntry entry) async {
    await _journalBox.put(entry.id, entry.toMap());
  }

  Future<void> softDeleteEntry(String id) async {
    final entry = getEntryById(id);
    if (entry != null) {
      final updated = entry.copyWith(
        isDeleted: true,
        deletedAt: DateTime.now(),
      );
      await saveEntry(updated);
    }
  }

  Future<void> restoreEntry(String id) async {
    final entry = getEntryById(id);
    if (entry != null) {
      final updated = entry.copyWith(
        isDeleted: false,
        deletedAt: null,
      );
      await saveEntry(updated);
    }
  }

  Future<void> permanentlyDeleteEntry(String id) async {
    await _journalBox.delete(id);
  }

  Future<void> clearRecycleBin() async {
    final bin = getRecycleBinEntries();
    for (final e in bin) {
      await _journalBox.delete(e.id);
    }
  }

  Future<void> toggleFavorite(String id) async {
    final entry = getEntryById(id);
    if (entry != null) {
      await saveEntry(entry.copyWith(isFavorite: !entry.isFavorite));
    }
  }

  Future<void> togglePin(String id) async {
    final entry = getEntryById(id);
    if (entry != null) {
      await saveEntry(entry.copyWith(isPinned: !entry.isPinned));
    }
  }

  Future<void> toggleArchive(String id) async {
    final entry = getEntryById(id);
    if (entry != null) {
      await saveEntry(entry.copyWith(isArchived: !entry.isArchived));
    }
  }

  // --- SETTINGS STORAGE ---

  dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue);
  }

  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  // --- BACKUP & RESTORE ---

  String exportToJson() {
    final entries = _journalBox.values
        .map((e) => JournalEntry.fromMap(Map<dynamic, dynamic>.from(e)).toMap())
        .toList();

    final data = {
      'version': '1.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'entries': entries,
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<int> importFromJson(String jsonString) async {
    final decoded = json.decode(jsonString) as Map<String, dynamic>;
    final List list = decoded['entries'] as List? ?? [];
    int importedCount = 0;

    for (final item in list) {
      final entry = JournalEntry.fromMap(Map<dynamic, dynamic>.from(item as Map));
      await saveEntry(entry);
      importedCount++;
    }
    return importedCount;
  }
}
