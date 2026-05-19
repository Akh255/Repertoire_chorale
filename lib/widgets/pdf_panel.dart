import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../models/choir_song.dart';
import 'empty_state.dart';

class PdfPanel extends StatelessWidget {
  const PdfPanel({super.key, required this.song});

  final ChoirSong song;

  @override
  Widget build(BuildContext context) {
    if (!song.hasPdf) {
      return const EmptyState(
        icon: Icons.picture_as_pdf,
        title: 'Partition absente',
        message: 'Ajoutez un PDF depuis l’espace administrateur.',
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SfPdfViewer.memory(song.pdfBytes!),
    );
  }
}
