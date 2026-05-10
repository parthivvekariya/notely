import 'package:flutter/foundation.dart';
import '../models/note.dart';
import '../services/notes_service.dart';

enum NotesStatus { idle, loading, success, error }

class NotesProvider extends ChangeNotifier {
  final NotesService _service = NotesService();

  String? _userId;
  List<Note> _notes = [];
  String _searchQuery = '';
  NotesStatus _status = NotesStatus.idle;
  String? _errorMessage;
  bool _isSaving = false;

  // ── Getters ────────────────────────────────────────────────────────────────

  NotesStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isSaving => _isSaving;
  String get searchQuery => _searchQuery;

  /// Returns filtered notes based on current [_searchQuery].
  List<Note> get notes {
    if (_searchQuery.isEmpty) return List.unmodifiable(_notes);
    final q = _searchQuery.toLowerCase();
    return _notes
        .where((n) =>
            n.title.toLowerCase().contains(q) ||
            n.content.toLowerCase().contains(q))
        .toList();
  }

  // ── User switching ─────────────────────────────────────────────────────────

  /// Called by the ProxyProvider when the auth user changes.
  Future<void> updateUser(String? userId) async {
    if (_userId == userId) return;
    _userId = userId;
    _notes = [];
    _searchQuery = '';
    if (userId != null) {
      await fetchNotes();
    } else {
      _status = NotesStatus.idle;
      notifyListeners();
    }
  }

  // ── CRUD ───────────────────────────────────────────────────────────────────

  Future<void> fetchNotes() async {
    if (_userId == null) return;
    _status = NotesStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _notes = await _service.fetchNotes(_userId!);
      _status = NotesStatus.success;
    } catch (e) {
      _status = NotesStatus.error;
      _errorMessage = _friendlyError(e);
    } finally {
      notifyListeners();
    }
  }

  Future<bool> createNote({
    required String title,
    required String content,
  }) async {
    if (_userId == null) return false;
    _isSaving = true;
    notifyListeners();

    try {
      final note = await _service.createNote(
        title: title,
        content: content,
        userId: _userId!,
      );
      _notes.insert(0, note);
      return true;
    } catch (e) {
      _errorMessage = _friendlyError(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateNote({
    required String id,
    required String title,
    required String content,
  }) async {
    _isSaving = true;
    notifyListeners();

    try {
      final updated = await _service.updateNote(
        id: id,
        title: title,
        content: content,
      );
      final index = _notes.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notes[index] = updated;
        // Re-sort: most recently updated first
        _notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      }
      return true;
    } catch (e) {
      _errorMessage = _friendlyError(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteNote(String id) async {
    // Optimistic removal
    final index = _notes.indexWhere((n) => n.id == id);
    Note? removed;
    if (index != -1) {
      removed = _notes.removeAt(index);
      notifyListeners();
    }

    try {
      await _service.deleteNote(id);
      return true;
    } catch (e) {
      // Rollback on failure
      if (removed != null) {
        _notes.insert(index, removed);
      }
      _errorMessage = _friendlyError(e);
      notifyListeners();
      return false;
    }
  }

  // ── Search ─────────────────────────────────────────────────────────────────

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _friendlyError(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('network') || msg.contains('socket')) {
      return 'No internet connection. Please check your network.';
    }
    if (msg.contains('permission') || msg.contains('unauthorized')) {
      return 'You do not have permission to perform this action.';
    }
    return 'Something went wrong. Please try again.';
  }
}
