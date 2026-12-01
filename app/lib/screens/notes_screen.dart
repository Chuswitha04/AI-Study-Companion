
import 'package:flutter/material.dart';

import '../models/note.dart';
import '../services/api_service.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Note> notes = [];

  bool isLoading = true;
  bool isSaving = false;
  String? loadError;

  final TextEditingController searchController =
      TextEditingController();

  String selectedSubject = 'All Subjects';

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadNotes() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      loadError = null;
    });

    try {
      final result = await ApiService.getNotes();

      if (!mounted) return;

      setState(() {
        notes = result;
        isLoading = false;

        if (selectedSubject != 'All Subjects' &&
            !notes.any((n) => n.subject == selectedSubject)) {
          selectedSubject = 'All Subjects';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        loadError = e.toString();
      });
    }
  }

  List<Note> get filteredNotes {
    final query = searchController.text.trim().toLowerCase();

    return notes.where((note) {
      final matchesSearch = note.title.toLowerCase().contains(query) ||
          note.subject.toLowerCase().contains(query) ||
          note.content.toLowerCase().contains(query);

      final matchesSubject = selectedSubject == 'All Subjects' ||
          note.subject == selectedSubject;

      return matchesSearch && matchesSubject;
    }).toList();
  }

  List<String> get subjects {
    final values = notes.map((n) => n.subject.trim()).toSet().toList();
    values.sort();

    return ['All Subjects', ...values];
  }

  Future<void> openNoteDialog({Note? existingNote}) async {
    if (isSaving) return;

    final result = await showDialog<Note>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _NoteDialog(existingNote: existingNote),
    );

    if (!mounted || result == null) return;

    setState(() {
      isSaving = true;
    });

    try {
      if (existingNote == null) {
        await ApiService.createNote(result);
      } else {
        await ApiService.updateNote(result);
      }

      if (!mounted) return;

      await loadNotes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existingNote == null
                ? 'Note saved successfully!'
                : 'Note updated successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Operation failed: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Future<void> removeNote(Note note) async {
    if (note.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Note?'),
        content: Text('Are you sure you want to delete "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    try {
      await ApiService.deleteNote(note.id!);

      if (!mounted) return;

      await loadNotes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note deleted successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayedNotes = filteredNotes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Study Companion'),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: isLoading ? null : loadNotes,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search title, subject or content',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            searchController.clear();
                            setState(() {});
                          },
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: DropdownButtonFormField<String>(
                initialValue: selectedSubject,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Filter by subject',
                  prefixIcon: const Icon(Icons.filter_list),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                items: subjects.map((subject) {
                  return DropdownMenuItem(
                    value: subject,
                    child: Text(subject),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    selectedSubject = value;
                  });
                },
              ),
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : loadError != null
                      ? _ErrorState(
                          message: loadError!,
                          onRetry: loadNotes,
                        )
                      : displayedNotes.isEmpty
                          ? _EmptyState(
                              hasNotes: notes.isNotEmpty,
                              onAdd: () => openNoteDialog(),
                            )
                          : RefreshIndicator(
                              onRefresh: loadNotes,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final wide =
                                      constraints.maxWidth > 700;

                                  return ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.fromLTRB(
                                      12, 4, 12, 100,
                                    ),
                                    itemCount: displayedNotes.length,
                                    itemBuilder: (context, index) {
                                      final note =
                                          displayedNotes[index];

                                      return Center(
                                        child: ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth: wide ? 850 : 600,
                                          ),
                                          child: Card(
                                            elevation: 1,
                                            margin: const EdgeInsets.only(
                                              bottom: 12,
                                            ),
                                            clipBehavior:
                                                Clip.antiAlias,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(12),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  CircleAvatar(
                                                    backgroundColor:
                                                        theme.colorScheme
                                                            .primaryContainer,
                                                    child: Icon(
                                                      Icons.menu_book_rounded,
                                                      color: theme
                                                          .colorScheme
                                                          .onPrimaryContainer,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          note.title,
                                                          style: theme
                                                              .textTheme
                                                              .titleMedium
                                                              ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          height: 6,
                                                        ),
                                                        Chip(
                                                          label: Text(
                                                            note.subject,
                                                          ),
                                                          visualDensity:
                                                              VisualDensity
                                                                  .compact,
                                                        ),
                                                        const SizedBox(
                                                          height: 4,
                                                        ),
                                                        Text(
                                                          note.content,
                                                          maxLines: 5,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                        if (note.createdAt
                                                            .isNotEmpty) ...[
                                                          const SizedBox(
                                                            height: 8,
                                                          ),
                                                          Text(
                                                            note.createdAt,
                                                            style: theme
                                                                .textTheme
                                                                .bodySmall,
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                  ),
                                                  PopupMenuButton<String>(
                                                    tooltip:
                                                        'Note actions',
                                                    onSelected: (value) {
                                                      if (value == 'edit') {
                                                        openNoteDialog(
                                                          existingNote: note,
                                                        );
                                                      } else if (value ==
                                                          'delete') {
                                                        removeNote(note);
                                                      }
                                                    },
                                                    itemBuilder: (_) => [
                                                      const PopupMenuItem(
                                                        value: 'edit',
                                                        child: Row(
                                                          children: [
                                                            Icon(Icons.edit),
                                                            SizedBox(
                                                              width: 8,
                                                            ),
                                                            Text('Edit'),
                                                          ],
                                                        ),
                                                      ),
                                                      const PopupMenuItem(
                                                        value: 'delete',
                                                        child: Row(
                                                          children: [
                                                            Icon(
                                                              Icons.delete,
                                                            ),
                                                            SizedBox(
                                                              width: 8,
                                                            ),
                                                            Text('Delete'),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: isSaving ? null : () => openNoteDialog(),
        icon: isSaving
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.add),
        label: Text(isSaving ? 'Saving...' : 'Add Note'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasNotes;
  final VoidCallback onAdd;

  const _EmptyState({
    required this.hasNotes,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasNotes
                  ? Icons.search_off_rounded
                  : Icons.menu_book_rounded,
              size: 70,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              hasNotes ? 'No matching notes' : 'No notes yet',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              hasNotes
                  ? 'Try a different search or subject.'
                  : 'Create your first study note to get started.',
              textAlign: TextAlign.center,
            ),
            if (!hasNotes) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Create Note'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 64,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load notes',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  final Note? existingNote;

  const _NoteDialog({this.existingNote});

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController titleController;
  late final TextEditingController subjectController;
  late final TextEditingController contentController;

  @override
  void initState() {
    super.initState();

    titleController =
        TextEditingController(text: widget.existingNote?.title ?? '');
    subjectController =
        TextEditingController(text: widget.existingNote?.subject ?? '');
    contentController =
        TextEditingController(text: widget.existingNote?.content ?? '');
  }

  @override
  void dispose() {
    titleController.dispose();
    subjectController.dispose();
    contentController.dispose();
    super.dispose();
  }

  void save() {
    if (!formKey.currentState!.validate()) return;

    final old = widget.existingNote;

    final note = Note(
      id: old?.id,
      title: titleController.text.trim(),
      subject: subjectController.text.trim(),
      content: contentController.text.trim(),
      createdAt: old?.createdAt ?? DateTime.now().toIso8601String(),
    );

    Navigator.of(context).pop(note);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existingNote != null;

    return AlertDialog(
      title: Text(editing ? 'Edit Study Note' : 'Add Study Note'),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                autofocus: !editing,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter a note title'
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: subjectController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter a subject'
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: contentController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Note Content',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Enter note content'
                        : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: save,
          child: Text(editing ? 'Update' : 'Save'),
        ),
      ],
    );
  }
}
