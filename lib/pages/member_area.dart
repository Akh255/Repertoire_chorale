import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/app_constants.dart';
import '../models/choir_song.dart';
import '../widgets/empty_state.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/song_browser.dart';
import '../widgets/song_detail.dart';

class MemberArea extends StatefulWidget {
  const MemberArea({super.key});

  @override
  State<MemberArea> createState() => _MemberAreaState();
}

class _MemberAreaState extends State<MemberArea> {
  String _query = '';
  String? _category;
  String? _voice;
  ChoirSong? _selected;

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Map>(songsBoxName);

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<Map> songsBox, _) {
        final songs = songsBox.values.map(ChoirSong.fromMap).toList()
          ..sort((a, b) => a.title.compareTo(b.title));
        final filtered = songs.where((song) {
          final haystack = '${song.title} ${song.composer}'.toLowerCase();
          final matchesQuery = haystack.contains(_query.toLowerCase());
          final matchesCategory =
              _category == null || song.category == _category;
          final matchesVoice =
              _category != partitionsCategory ||
              _voice == null ||
              song.voices.contains(_voice);
          return matchesQuery && matchesCategory && matchesVoice;
        }).toList();
        final selected = filtered.contains(_selected)
            ? _selected
            : filtered.isEmpty
            ? null
            : filtered.first;

        return PageScaffold(
          title: 'Répertoire de la Chorale Mont Sinai',
          subtitle:
              'Partitions, paroles et fichiers audio accessibles sans inscription.',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoPane = constraints.maxWidth >= 900;
              final list = SongBrowser(
                songs: filtered,
                selected: selected,
                activeCategory: _category,
                activeVoice: _voice,
                onQueryChanged: (value) => setState(() => _query = value),
                onCategoryChanged: (value) => setState(() {
                  _category = value;
                  if (_category != partitionsCategory) _voice = null;
                }),
                onVoiceChanged: (value) => setState(() => _voice = value),
                onSelected: (song) => setState(() => _selected = song),
              );

              if (!twoPane) {
                return selected == null
                    ? list
                    : SongDetail(
                        song: selected,
                        compact: true,
                        onBack: () => setState(() => _selected = null),
                      );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 360, child: list),
                  const SizedBox(width: 24),
                  Expanded(
                    child: selected == null
                        ? const EmptyState(
                            icon: Icons.queue_music,
                            title: 'Aucun morceau',
                            message:
                                'Ajoutez un morceau depuis l’espace administrateur.',
                          )
                        : SongDetail(song: selected),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
