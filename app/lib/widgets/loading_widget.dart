
import 'package:flutter/material.dart';

class NotesLoadingWidget extends StatelessWidget {
  const NotesLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading your study notes...'),
        ],
      ),
    );
  }
}
