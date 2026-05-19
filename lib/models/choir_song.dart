import 'dart:typed_data';

import '../core/app_constants.dart';

class ChoirSong {
  ChoirSong({
    required this.id,
    required this.title,
    required this.category,
    required this.composer,
    required this.voices,
    required this.lyrics,
    this.pdfName,
    this.pdfBytes,
    this.audioName,
    this.audioBytes,
  });

  final String id;
  final String title;
  final String category;
  final String composer;
  final List<String> voices;
  final String lyrics;
  final String? pdfName;
  final Uint8List? pdfBytes;
  final String? audioName;
  final Uint8List? audioBytes;

  bool get hasPdf => pdfBytes != null && pdfBytes!.isNotEmpty;
  bool get hasAudio => audioBytes != null && audioBytes!.isNotEmpty;

  ChoirSong copyWith({
    String? title,
    String? category,
    String? composer,
    List<String>? voices,
    String? lyrics,
    String? pdfName,
    Uint8List? pdfBytes,
    bool clearPdf = false,
    String? audioName,
    Uint8List? audioBytes,
    bool clearAudio = false,
  }) {
    return ChoirSong(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      composer: composer ?? this.composer,
      voices: voices ?? this.voices,
      lyrics: lyrics ?? this.lyrics,
      pdfName: clearPdf ? null : pdfName ?? this.pdfName,
      pdfBytes: clearPdf ? null : pdfBytes ?? this.pdfBytes,
      audioName: clearAudio ? null : audioName ?? this.audioName,
      audioBytes: clearAudio ? null : audioBytes ?? this.audioBytes,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'composer': composer,
    'voices': voices,
    'lyrics': lyrics,
    'pdfName': pdfName,
    'pdfBytes': pdfBytes,
    'audioName': audioName,
    'audioBytes': audioBytes,
  };

  factory ChoirSong.fromMap(Map map) {
    return ChoirSong(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      category: map['category'] as String? ?? partitionsCategory,
      composer: map['composer'] as String? ?? '',
      voices: List<String>.from(map['voices'] as List? ?? const []),
      lyrics: map['lyrics'] as String? ?? '',
      pdfName: map['pdfName'] as String?,
      pdfBytes: map['pdfBytes'] as Uint8List?,
      audioName: map['audioName'] as String?,
      audioBytes: map['audioBytes'] as Uint8List?,
    );
  }
}
