import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/note.dart';

class NotesService {
  final SupabaseClient _client = Supabase.instance.client;
  static const String _table = 'notes';

  /// Fetches all notes for [userId], ordered by most recently updated.
  /// RLS on the Supabase side guarantees users only see their own rows.
  Future<List<Note>> fetchNotes(String userId) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('user_id', userId)
        .order('updated_at', ascending: false);

    return (response as List<dynamic>)
        .map((row) => Note.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Creates a new note and returns the persisted [Note] with server-generated
  /// `id` and `created_at`.
  Future<Note> createNote({
    required String title,
    required String content,
    required String userId,
  }) async {
    final response = await _client
        .from(_table)
        .insert({
          'title': title,
          'content': content,
          'user_id': userId,
        })
        .select()
        .single();

    return Note.fromMap(response as Map<String, dynamic>);
  }

  /// Updates an existing note's [title] and [content].
  /// Only the owner can update (enforced by RLS).
  Future<Note> updateNote({
    required String id,
    required String title,
    required String content,
  }) async {
    final response = await _client
        .from(_table)
        .update({
          'title': title,
          'content': content,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id)
        .select()
        .single();

    return Note.fromMap(response as Map<String, dynamic>);
  }

  /// Deletes the note with the given [id].
  /// Only the owner can delete (enforced by RLS).
  Future<void> deleteNote(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}
