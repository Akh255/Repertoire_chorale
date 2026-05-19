import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/app_constants.dart';
import '../models/admin_account.dart';
import '../services/password_hash.dart';
import 'empty_state.dart';

class AdminAccountsManager extends StatelessWidget {
  const AdminAccountsManager({super.key, required this.currentAdminId});

  final String currentAdminId;

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Map>(adminsBoxName);

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<Map> adminsBox, _) {
        final admins = adminsBox.values.map(AdminAccount.fromMap).toList()
          ..sort((a, b) => a.name.compareTo(b.name));

        if (admins.isEmpty) {
          return const EmptyState(
            icon: Icons.group_off,
            title: 'Aucun administrateur',
            message: 'Les comptes créés apparaîtront ici.',
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${admins.length} / $maxAdmins administrateurs',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: admins.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final admin = admins[index];
                  final isCurrent = admin.id == currentAdminId;

                  return Card(
                    margin: EdgeInsets.zero,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: ListTile(
                      leading: Icon(
                        isCurrent
                            ? Icons.admin_panel_settings
                            : Icons.person_outline,
                      ),
                      title: Text(admin.name),
                      subtitle: Text(
                        isCurrent
                            ? 'Compte actuellement connecté'
                            : 'Compte administrateur',
                      ),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                            tooltip: 'Réinitialiser le mot de passe',
                            icon: const Icon(Icons.lock_reset),
                            onPressed: () => _resetPassword(context, admin),
                          ),
                          IconButton(
                            tooltip: isCurrent
                                ? 'Impossible de supprimer le compte connecté'
                                : 'Supprimer',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: isCurrent
                                ? null
                                : () => _deleteAdmin(context, admin),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAdmin(BuildContext context, AdminAccount admin) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cet administrateur ?'),
        content: Text('Le compte "${admin.name}" ne pourra plus se connecter.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: const Text('Supprimer'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await Hive.box<Map>(adminsBoxName).delete(admin.id);
  }

  Future<void> _resetPassword(BuildContext context, AdminAccount admin) async {
    final passwordController = TextEditingController();
    final confirmationController = TextEditingController();
    String? error;

    final newPassword = await showDialog<String>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Nouveau mot de passe pour ${admin.name}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Nouveau mot de passe',
                      errorText: error,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmationController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirmer le mot de passe',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annuler'),
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Enregistrer'),
                  onPressed: () {
                    final password = passwordController.text;
                    final confirmation = confirmationController.text;

                    if (password.length < 6) {
                      setDialogState(() {
                        error = '6 caractères minimum';
                      });
                      return;
                    }

                    if (password != confirmation) {
                      setDialogState(() {
                        error = 'Les mots de passe ne correspondent pas';
                      });
                      return;
                    }

                    Navigator.pop(context, password);
                  },
                ),
              ],
            );
          },
        );
      },
    );

    passwordController.dispose();
    confirmationController.dispose();

    if (newPassword == null) return;

    final updated = AdminAccount(
      id: admin.id,
      name: admin.name,
      passwordHash: hashPassword(newPassword),
    );
    await Hive.box<Map>(adminsBoxName).put(updated.id, updated.toMap());
  }
}
