import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/choir_song.dart';
import 'empty_state.dart';

class AdminSongList extends StatelessWidget {
  const AdminSongList({
    super.key,
    required this.songs,
    required this.selected,
    required this.onEdit,
    required this.onDelete,
  });

  final List<ChoirSong> songs;
  final ChoirSong? selected;
  final ValueChanged<ChoirSong> onEdit;
  final ValueChanged<ChoirSong> onDelete;

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty) {
      return const EmptyState(
        icon: Icons.library_add,
        title: 'Répertoire vide',
        message: 'Créez le premier morceau de la chorale.',
      );
    }

    return ListView.separated(
      itemCount: songs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final song = songs[index];
        return Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: selected?.id == song.id
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: ListTile(
            title: Text(song.title.isEmpty ? 'Sans titre' : song.title),
            subtitle: Text(
              [
                song.category,
                if (song.category == partitionsCategory &&
                    song.voices.isNotEmpty)
                  song.voices.join(', '),
              ].join(' - '),
            ),
            onTap: () => onEdit(song),
            trailing: IconButton(
              tooltip: 'Supprimer',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => onDelete(song),
            ),
          ),
        );
      },
    );
  }
}
