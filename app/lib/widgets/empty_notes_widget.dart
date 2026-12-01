
import 'package:flutter/material.dart';

class EmptyNotesWidget extends StatelessWidget {
  final VoidCallback onAddNote;

  const EmptyNotesWidget({
    super.key,
    required this.onAddNote,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 72,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                'No notes yet',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Create your first study note to organize '
                'your learning.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onAddNote,
                icon: const Icon(Icons.add),
                label: const Text('Add Note'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
