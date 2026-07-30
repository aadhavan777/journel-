import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/models/journal_entry.dart';
import '../core/services/storage_service.dart';
import '../repositories/journal_repository.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return JournalRepository(ref.watch(storageServiceProvider));
});

class JournalListNotifier extends StateNotifier<List<JournalEntry>> {
  final JournalRepository _repository;

  JournalListNotifier(this._repository) : super([]) {
    refresh();
  }

  void refresh() {
    state = _repository.getActiveEntries();
  }

  Future<void> saveEntry(JournalEntry entry) async {
    await _repository.saveEntry(entry);
    refresh();
  }

  Future<void> deleteEntry(String id) async {
    await _repository.softDeleteEntry(id);
    refresh();
  }

  Future<void> toggleFavorite(String id) async {
    await _repository.toggleFavorite(id);
    refresh();
  }

  Future<void> togglePin(String id) async {
    await _repository.togglePin(id);
    refresh();
  }

  Future<void> toggleArchive(String id) async {
    await _repository.toggleArchive(id);
    refresh();
  }
}

final journalListProvider = StateNotifierProvider<JournalListNotifier, List<JournalEntry>>((ref) {
  return JournalListNotifier(ref.watch(journalRepositoryProvider));
});

final favoriteEntriesProvider = Provider<List<JournalEntry>>((ref) {
  final entries = ref.watch(journalListProvider);
  return entries.where((e) => e.isFavorite).toList();
});

final pinnedEntriesProvider = Provider<List<JournalEntry>>((ref) {
  final entries = ref.watch(journalListProvider);
  return entries.where((e) => e.isPinned).toList();
});

final archivedEntriesProvider = Provider<List<JournalEntry>>((ref) {
  final repo = ref.watch(journalRepositoryProvider);
  return repo.getArchivedEntries();
});

final recycleBinEntriesProvider = Provider<List<JournalEntry>>((ref) {
  final repo = ref.watch(journalRepositoryProvider);
  return repo.getRecycleBinEntries();
});
