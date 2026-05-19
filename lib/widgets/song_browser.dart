import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/choir_song.dart';
import 'empty_state.dart';

class SongBrowser extends StatelessWidget {
  const SongBrowser({
    super.key,
    required this.songs,
    required this.selected,
    required this.activeCategory,
    required this.activeVoice,
    required this.onQueryChanged,
    required this.onCategoryChanged,
    required this.onVoiceChanged,
    required this.onSelected,
  });

  final List<ChoirSong> songs;
  final ChoirSong? selected;
  final String? activeCategory;
  final String? activeVoice;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<String?> onVoiceChanged;
  final ValueChanged<ChoirSong> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            labelText: 'Rechercher un morceau',
            border: OutlineInputBorder(),
          ),
          onChanged: onQueryChanged,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              label: const Text('Toutes les catégories'),
              selected: activeCategory == null,
              onSelected: (_) => onCategoryChanged(null),
            ),
            for (final category in musicCategories)
              FilterChip(
                label: Text(category),
                selected: activeCategory == category,
                onSelected: (_) => onCategoryChanged(category),
              ),
          ],
        ),
        if (activeCategory == partitionsCategory) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilterChip(
                label: const Text('Toutes les voix'),
                selected: activeVoice == null,
                onSelected: (_) => onVoiceChanged(null),
              ),
              for (final voice in voices)
                FilterChip(
                  label: Text(voice),
                  selected: activeVoice == voice,
                  onSelected: (_) => onVoiceChanged(voice),
                ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        Expanded(
          child: songs.isEmpty
              ? const EmptyState(
                  icon: Icons.search_off,
                  title: 'Aucun résultat',
                  message: 'Essayez une autre recherche ou une autre voix.',
                )
              : ListView.separated(
                  itemCount: songs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final song = songs[index];
                    return Card(
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(
                          color: selected?.id == song.id
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      child: ListTile(
                        selected: selected?.id == song.id,
                        title: Text(song.title),
                        subtitle: Text(
                          [
                            song.category,
                            if (song.composer.isNotEmpty) song.composer,
                            if (song.category == partitionsCategory &&
                                song.voices.isNotEmpty)
                              song.voices.join(', '),
                          ].join(' - '),
                        ),
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            if (song.hasPdf) const Icon(Icons.picture_as_pdf),
                            if (song.hasAudio) const Icon(Icons.volume_up),
                          ],
                        ),
                        onTap: () => onSelected(song),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
