import '../entities/history_entry.dart';

/// Persistence contract for processing history (SRS §7.3, §11.5).
abstract interface class HistoryRepository {
  /// Emits history (newest first) on every change.
  Stream<List<HistoryEntry>> watchAll();

  /// One-shot read (newest first).
  Future<List<HistoryEntry>> getAll();

  /// Appends an entry.
  Future<void> add(HistoryEntry entry);

  /// Removes a single entry by id.
  Future<void> remove(String id);

  /// Removes several entries at once (bulk delete).
  Future<void> removeMany(Iterable<String> ids);

  /// Sets (or clears, when [label] is null) a user-facing display label for
  /// an entry, shown instead of the output filename in the Library.
  Future<void> rename(String id, String? label);

  /// Removes all history.
  Future<void> clear();
}
