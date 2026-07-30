import '../core/models/journal_entry.dart';
import '../core/services/storage_service.dart';

class JournalRepository {
  final StorageService _storageService;

  JournalRepository(this._storageService);

  List<JournalEntry> getActiveEntries() => _storageService.getActiveEntries();
  List<JournalEntry> getFavoriteEntries() => _storageService.getFavoriteEntries();
  List<JournalEntry> getPinnedEntries() => _storageService.getPinnedEntries();
  List<JournalEntry> getArchivedEntries() => _storageService.getArchivedEntries();
  List<JournalEntry> getRecycleBinEntries() => _storageService.getRecycleBinEntries();

  JournalEntry? getEntryById(String id) => _storageService.getEntryById(id);

  Future<void> saveEntry(JournalEntry entry) => _storageService.saveEntry(entry);
  Future<void> softDeleteEntry(String id) => _storageService.softDeleteEntry(id);
  Future<void> restoreEntry(String id) => _storageService.restoreEntry(id);
  Future<void> permanentlyDeleteEntry(String id) => _storageService.permanentlyDeleteEntry(id);
  Future<void> clearRecycleBin() => _storageService.clearRecycleBin();

  Future<void> toggleFavorite(String id) => _storageService.toggleFavorite(id);
  Future<void> togglePin(String id) => _storageService.togglePin(id);
  Future<void> toggleArchive(String id) => _storageService.toggleArchive(id);

  String exportToJson() => _storageService.exportToJson();
  Future<int> importFromJson(String json) => _storageService.importFromJson(json);
}
