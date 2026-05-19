import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/app_constants.dart';
import '../models/choir_song.dart';
import 'file_selector_tile.dart';

class SongEditor extends StatefulWidget {
  const SongEditor({
    super.key,
    required this.song,
    required this.onSaved,
    required this.onCancel,
  });

  final ChoirSong song;
  final ValueChanged<ChoirSong> onSaved;
  final VoidCallback onCancel;

  @override
  State<SongEditor> createState() => _SongEditorState();
}

class _SongEditorState extends State<SongEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _composerController;
  late final TextEditingController _lyricsController;
  late String _category;
  late List<String> _selectedVoices;
  String? _pdfName;
  Uint8List? _pdfBytes;
  String? _audioName;
  Uint8List? _audioBytes;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.song.title);
    _composerController = TextEditingController(text: widget.song.composer);
    _lyricsController = TextEditingController(text: widget.song.lyrics);
    _category = widget.song.category;
    _selectedVoices = [...widget.song.voices];
    _pdfName = widget.song.pdfName;
    _pdfBytes = widget.song.pdfBytes;
    _audioName = widget.song.audioName;
    _audioBytes = widget.song.audioBytes;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _composerController.dispose();
    _lyricsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Titre du morceau',
              border: OutlineInputBorder(),
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Titre obligatoire'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _composerController,
            decoration: const InputDecoration(
              labelText: 'Compositeur / arrangement',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(
              labelText: 'Catégorie',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final category in musicCategories)
                DropdownMenuItem(value: category, child: Text(category)),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _category = value;
                if (_category != partitionsCategory) _selectedVoices.clear();
              });
            },
          ),
          if (_category == partitionsCategory) ...[
            const SizedBox(height: 12),
            Text('Voix', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final voice in voices)
                  FilterChip(
                    label: Text(voice),
                    selected: _selectedVoices.contains(voice),
                    onSelected: (selected) {
                      setState(() {
                        selected
                            ? _selectedVoices.add(voice)
                            : _selectedVoices.remove(voice);
                      });
                    },
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: _lyricsController,
            minLines: 8,
            maxLines: 16,
            decoration: const InputDecoration(
              alignLabelWithHint: true,
              labelText: 'Paroles',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FileSelectorTile(
            icon: Icons.picture_as_pdf,
            title: 'Partition PDF',
            fileName: _pdfName,
            onPick: () => _pickFile(
              extensions: const ['pdf'],
              onPicked: (file) => setState(() {
                _pdfName = file.name;
                _pdfBytes = file.bytes;
              }),
            ),
            onClear: _pdfName == null
                ? null
                : () => setState(() {
                    _pdfName = null;
                    _pdfBytes = null;
                  }),
          ),
          const SizedBox(height: 10),
          FileSelectorTile(
            icon: Icons.audio_file,
            title: 'Fichier audio MP3',
            fileName: _audioName,
            onPick: () => _pickFile(
              extensions: const ['mp3'],
              onPicked: (file) => setState(() {
                _audioName = file.name;
                _audioBytes = file.bytes;
              }),
            ),
            onClear: _audioName == null
                ? null
                : () => setState(() {
                    _audioName = null;
                    _audioBytes = null;
                  }),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.end,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.close),
                label: const Text('Annuler'),
                onPressed: widget.onCancel,
              ),
              FilledButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Enregistrer'),
                onPressed: _save,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickFile({
    required List<String> extensions,
    required ValueChanged<PlatformFile> onPicked,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      withData: true,
    );

    final file = result?.files.single;
    if (file == null || file.bytes == null) return;
    onPicked(file);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSaved(
      widget.song.copyWith(
        title: _titleController.text.trim(),
        category: _category,
        composer: _composerController.text.trim(),
        voices: _category == partitionsCategory ? _selectedVoices : const [],
        lyrics: _lyricsController.text.trim(),
        pdfName: _pdfName,
        pdfBytes: _pdfBytes,
        clearPdf: _pdfName == null,
        audioName: _audioName,
        audioBytes: _audioBytes,
        clearAudio: _audioName == null,
      ),
    );
  }
}
