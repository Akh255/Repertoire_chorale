import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/app_constants.dart';
import '../models/choir_song.dart';
import 'admin_accounts_manager.dart';
import 'admin_song_list.dart';
import 'empty_state.dart';
import 'page_scaffold.dart';
import 'song_editor.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({
    super.key,
    required this.adminId,
    required this.adminName,
    required this.onLogout,
  });

  final String adminId;
  final String adminName;
  final VoidCallback onLogout;

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  ChoirSong? _editing;
  bool _showAdministrators = false;

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Map>(songsBoxName);

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<Map> songsBox, _) {
        final songs = songsBox.values.map(ChoirSong.fromMap).toList()
          ..sort((a, b) => a.title.compareTo(b.title));

        return PageScaffold(
          title: _showAdministrators
              ? 'Administrateurs'
              : 'Gestion du répertoire',
          subtitle: _showAdministrators
              ? 'Connecté : ${widget.adminName}. Consultez et gérez les comptes administrateurs.'
              : 'Connecté : ${widget.adminName}. Ajoutez, modifiez ou supprimez les morceaux.',
          actions: [
            if (_showAdministrators)
              OutlinedButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: const Text('Répertoire'),
                onPressed: () => setState(() => _showAdministrators = false),
              )
            else ...[
              FilledButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Nouveau morceau'),
                onPressed: () => setState(
                  () => _editing = ChoirSong(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    title: '',
                    category: partitionsCategory,
                    composer: '',
                    voices: const [],
                    lyrics: '',
                  ),
                ),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.group),
                label: const Text('Administrateurs'),
                onPressed: () => setState(() {
                  _showAdministrators = true;
                  _editing = null;
                }),
              ),
            ],
            OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Déconnexion'),
              onPressed: widget.onLogout,
            ),
          ],
          child: _showAdministrators
              ? AdminAccountsManager(currentAdminId: widget.adminId)
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final twoPane = constraints.maxWidth >= 920;
                    final list = AdminSongList(
                      songs: songs,
                      selected: _editing,
                      onEdit: (song) => setState(() => _editing = song),
                      onDelete: _deleteSong,
                    );
                    final form = _editing == null
                        ? const EmptyState(
                            icon: Icons.edit_note,
                            title: 'Sélectionnez un morceau',
                            message:
                                'Ou créez un nouveau morceau pour commencer.',
                          )
                        : SongEditor(
                            key: ValueKey(_editing!.id),
                            song: _editing!,
                            onSaved: (song) async {
                              await songsBox.put(song.id, song.toMap());
                              setState(() => _editing = song);
                            },
                            onCancel: () => setState(() => _editing = null),
                          );

                    if (!twoPane) {
                      return _editing == null ? list : form;
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 360, child: list),
                        const SizedBox(width: 24),
                        Expanded(child: form),
                      ],
                    );
                  },
                ),
        );
      },
    );
  }

  Future<void> _deleteSong(ChoirSong song) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le morceau ?'),
        content: Text('Le morceau "${song.title}" sera retiré du répertoire.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await Hive.box<Map>(songsBoxName).delete(song.id);
    if (_editing?.id == song.id) setState(() => _editing = null);
  }
}
