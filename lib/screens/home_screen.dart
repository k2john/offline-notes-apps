import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/notes_dao.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> _notes = [];
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await NotesDao.getAll();
    setState(() => _notes = notes);
  }

  Future<void> _search(String query) async {
    if (query.isEmpty) {
      _loadNotes();
    } else {
      final notes = await NotesDao.search(query);
      setState(() => _notes = notes);
    }
  }

  Future<void> _addNote() async {
    final result = await showDialog<Note>(
      context: context,
      builder: (ctx) => _NoteDialog(),
    );
    if (result != null) {
      await NotesDao.insert(result);
      _loadNotes();
    }
  }

  Future<void> _deleteNote(int id) async {
    await NotesDao.delete(id);
    _loadNotes();
  }

  Future<void> _toggleFav(Note note) async {
    await NotesDao.toggleFavorite(note.id!, !note.isFavorite);
    _loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: _search,
            ),
          ),
          Expanded(
            child: _notes.isEmpty
                ? const Center(child: Text('No notes yet'))
                : ListView.builder(
                    itemCount: _notes.length,
                    itemBuilder: (ctx, i) {
                      final note = _notes[i];
                      return ListTile(
                        title: Text(note.title),
                        subtitle: Text(note.content, maxLines: 1),
                        leading: IconButton(
                          icon: Icon(
                            note.isFavorite ? Icons.star : Icons.star_border,
                            color: note.isFavorite ? Colors.amber : null,
                          ),
                          onPressed: () => _toggleFav(note),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteNote(note.id!),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Note'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          TextField(
            controller: _contentCtrl,
            decoration: const InputDecoration(labelText: 'Content'),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_titleCtrl.text.isEmpty) return;
            Navigator.pop(
              context,
              Note(title: _titleCtrl.text, content: _contentCtrl.text),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
