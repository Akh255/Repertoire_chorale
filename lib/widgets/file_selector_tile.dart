import 'package:flutter/material.dart';

class FileSelectorTile extends StatelessWidget {
  const FileSelectorTile({
    super.key,
    required this.icon,
    required this.title,
    required this.fileName,
    required this.onPick,
    required this.onClear,
  });

  final IconData icon;
  final String title;
  final String? fileName;
  final VoidCallback onPick;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(fileName ?? 'Aucun fichier sélectionné'),
        trailing: Wrap(
          spacing: 4,
          children: [
            IconButton(
              tooltip: 'Choisir',
              icon: const Icon(Icons.upload_file),
              onPressed: onPick,
            ),
            IconButton(
              tooltip: 'Retirer',
              icon: const Icon(Icons.clear),
              onPressed: onClear,
            ),
          ],
        ),
      ),
    );
  }
}
