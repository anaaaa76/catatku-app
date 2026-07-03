import 'dart:async';

import 'package:flutter/material.dart';

import '../data/note_repository.dart';

import '../domain/note.dart';
import '../services/auth_service.dart';
import '../services/pdf_export_service.dart';
import 'note_form_dialog.dart';

import 'note_tile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _repo = NoteRepository();
  final _auth = AuthService();

  late final ValueNotifier<String?> _username;


  bool _loading = true;
  List<Note> _notes = [];

  final _searchController = TextEditingController();
  String _currentSearch = '';

  @override
  void initState() {
    super.initState();
    _username = AuthService.username;
    _refresh();
  }


  Timer? _searchDebounce;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      _notes = _currentSearch.isEmpty
          ? await _repo.getAll()
          : await _repo.search(_currentSearch);
    } finally {
      setState(() => _loading = false);
    }
  }


  Future<void> _addOrEdit({required Note? initial}) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return NoteFormDialog(
          initial: initial,
          onSubmit: (title, content) async {
            if (initial == null) {
              await _repo.create(
                Note(
                  title: title,
                  content: content,
                  createdAt: DateTime.now().millisecondsSinceEpoch,
                ),
              );
            } else {
              await _repo.update(
                initial.copyWith(
                  title: title,
                  content: content,
                  createdAt: initial.createdAt,
                ),
              );
            }
            if (mounted) {
              await _refresh();
            }
          },
        );
      },
    );
  }

  Future<void> _delete(Note note) async {
    final id = note.id;
    if (id == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: Text('"${note.title}" akan dihapus. Tidak bisa dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await _repo.delete(id);
    if (mounted) {
      await _refresh();
    }
  }

  Future<void> _logout() async {
    await _auth.logout();

    if (!mounted) return;

    // Kembali ke login dan bersihkan history
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ValueListenableBuilder<String?>(
          valueListenable: _username,
          builder: (context, value, _) {
            final u = value?.isNotEmpty == true ? value! : '-';
            return Text('Catatku · $u');
          },
        ),

        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () async {
              final username = _auth.currentUsername ?? '-';
              await PdfExportService.exportNotesToPdf(
                username: username,
                notes: _notes,
              );
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_outlined),

            onPressed: _logout,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari catatan...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: _currentSearch.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _currentSearch = '');
                          _refresh();
                        },
                      ),
              ),
              onChanged: (v) {
                setState(() => _currentSearch = v.trim());

                _searchDebounce?.cancel();
                _searchDebounce = Timer(const Duration(milliseconds: 400), () {
                  if (mounted) _refresh();
                });
              },

            ),
          ),
        ),
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: _notes.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      children: [
                        const SizedBox(height: 24),
                        Center(
                          child: Column(
                            children: [
                              const Icon(Icons.note_outlined, size: 52),
                              const SizedBox(height: 12),
                              Text(
                                'Belum ada catatan',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Klik tombol "Tambah" untuk mulai menulis.',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: const Color(0xFF64748B),
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    )

                  : ListView.separated(
                      itemCount: _notes.length,
                      padding: const EdgeInsets.all(12),
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final note = _notes[index];
                        return NoteTile(
                          note: note,
                          onEdit: () => _addOrEdit(initial: note),
                          onDelete: () => _delete(note),
                        );
                      },
                    ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrEdit(initial: null),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

    );
  }
}

