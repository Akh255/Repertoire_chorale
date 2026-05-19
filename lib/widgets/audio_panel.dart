import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../models/choir_song.dart';
import 'empty_state.dart';

class AudioPanel extends StatefulWidget {
  const AudioPanel({super.key, required this.song});

  final ChoirSong song;

  @override
  State<AudioPanel> createState() => _AudioPanelState();
}

class _AudioPanelState extends State<AudioPanel> {
  late final AudioPlayer _player;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _loadAudio();
  }

  @override
  void didUpdateWidget(covariant AudioPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.song.id != widget.song.id ||
        oldWidget.song.audioBytes != widget.song.audioBytes) {
      _loadAudio();
    }
  }

  Future<void> _loadAudio() async {
    if (!widget.song.hasAudio) {
      setState(() => _loading = false);
      return;
    }

    setState(() => _loading = true);
    final data = base64Encode(widget.song.audioBytes!);
    await _player.setUrl('data:audio/mpeg;base64,$data');
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.song.hasAudio) {
      return const EmptyState(
        icon: Icons.headphones,
        title: 'Audio absent',
        message: 'Ajoutez un MP3 depuis l’espace administrateur.',
      );
    }

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return StreamBuilder<PlayerState>(
      stream: _player.playerStateStream,
      builder: (context, snapshot) {
        final playing = snapshot.data?.playing ?? false;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.album,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(widget.song.audioName ?? 'Fichier audio'),
                const SizedBox(height: 18),
                FilledButton.icon(
                  icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                  label: Text(playing ? 'Pause' : 'Lire'),
                  onPressed: () => playing ? _player.pause() : _player.play(),
                ),
                StreamBuilder<Duration>(
                  stream: _player.positionStream,
                  builder: (context, positionSnapshot) {
                    final position = positionSnapshot.data ?? Duration.zero;
                    final duration = _player.duration ?? Duration.zero;
                    return Slider(
                      value: position.inMilliseconds
                          .clamp(0, duration.inMilliseconds)
                          .toDouble(),
                      max: duration.inMilliseconds <= 0
                          ? 1
                          : duration.inMilliseconds.toDouble(),
                      onChanged: (value) =>
                          _player.seek(Duration(milliseconds: value.round())),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
