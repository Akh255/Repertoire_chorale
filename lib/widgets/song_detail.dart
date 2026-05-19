import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/choir_song.dart';
import 'audio_panel.dart';
import 'lyrics_view.dart';
import 'pdf_panel.dart';

class SongDetail extends StatelessWidget {
  const SongDetail({
    super.key,
    required this.song,
    this.compact = false,
    this.onBack,
  });

  final ChoirSong song;
  final bool compact;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (compact)
            IconButton.filledTonal(
              tooltip: 'Retour',
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack,
            ),
          Text(song.title, style: Theme.of(context).textTheme.headlineSmall),
          if (song.composer.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(song.composer),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(song.category)),
              if (song.category == partitionsCategory)
                for (final voice in song.voices) Chip(label: Text(voice)),
            ],
          ),
          const SizedBox(height: 16),
          const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.notes), text: 'Paroles'),
              Tab(icon: Icon(Icons.picture_as_pdf), text: 'Partition'),
              Tab(icon: Icon(Icons.headphones), text: 'Audio'),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TabBarView(
              children: [
                LyricsView(lyrics: song.lyrics),
                PdfPanel(song: song),
                AudioPanel(song: song),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
