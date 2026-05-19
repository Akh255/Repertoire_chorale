import 'package:flutter/material.dart';

import 'empty_state.dart';

class LyricsView extends StatelessWidget {
  const LyricsView({super.key, required this.lyrics});

  final String lyrics;

  @override
  Widget build(BuildContext context) {
    if (lyrics.trim().isEmpty) {
      return const EmptyState(
        icon: Icons.notes,
        title: 'Paroles absentes',
        message: 'Les paroles seront visibles ici après ajout.',
      );
    }

    return SingleChildScrollView(
      child: SelectableText(
        lyrics,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
      ),
    );
  }
}
