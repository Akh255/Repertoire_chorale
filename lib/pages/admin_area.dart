import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/app_constants.dart';
import '../models/admin_account.dart';
import '../services/password_hash.dart';
import '../widgets/admin_dashboard.dart';
import '../widgets/page_scaffold.dart';

class AdminArea extends StatefulWidget {
  const AdminArea({super.key});

  @override
  State<AdminArea> createState() => _AdminAreaState();
}

class _AdminAreaState extends State<AdminArea> {
  AdminAccount? _authenticated;
  bool _creatingAccount = false;
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_authenticated != null) {
      return AdminDashboard(
        adminId: _authenticated!.id,
        adminName: _authenticated!.name,
        onLogout: () => setState(() => _authenticated = null),
      );
    }

    final box = Hive.box<Map>(adminsBoxName);

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<Map> adminsBox, _) {
        final admins = adminsBox.values.map(AdminAccount.fromMap).toList()
          ..sort((a, b) => a.name.compareTo(b.name));
        final canCreate = admins.length < maxAdmins;
        final mustCreateFirst = admins.isEmpty;
        final creating = mustCreateFirst || _creatingAccount;

        return PageScaffold(
          title: 'Espace administrateur',
          subtitle: creating
              ? 'Créez un compte administrateur pour gérer le répertoire.'
              : 'Connectez-vous avec votre compte administrateur.',
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        creating
                            ? 'Créer un compte administrateur'
                            : 'Connexion administrateur',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text('${admins.length} / $maxAdmins administrateurs'),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.person),
                          labelText: 'Nom administrateur',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock),
                          labelText: 'Mot de passe',
                          errorText: _error,
                          border: const OutlineInputBorder(),
                        ),
                        onSubmitted: (_) => creating
                            ? _createAccount(adminsBox, admins)
                            : _login(admins),
                      ),
                      if (creating) ...[
                        const SizedBox(height: 12),
                        TextField(
                          controller: _confirmPasswordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.lock_reset),
                            labelText: 'Confirmer le mot de passe',
                            border: OutlineInputBorder(),
                          ),
                          onSubmitted: (_) => _createAccount(adminsBox, admins),
                        ),
                      ],
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        icon: Icon(creating ? Icons.person_add : Icons.login),
                        label: Text(
                          creating ? 'Créer le compte' : 'Se connecter',
                        ),
                        onPressed: creating
                            ? () => _createAccount(adminsBox, admins)
                            : () => _login(admins),
                      ),
                      if (!mustCreateFirst) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          icon: Icon(
                            creating ? Icons.arrow_back : Icons.person_add_alt,
                          ),
                          label: Text(
                            creating
                                ? 'Retour à la connexion'
                                : canCreate
                                ? 'Créer un autre administrateur'
                                : 'Limite de 4 administrateurs atteinte',
                          ),
                          onPressed: canCreate || creating
                              ? () => setState(() {
                                  _creatingAccount = !_creatingAccount;
                                  _error = null;
                                  _passwordController.clear();
                                  _confirmPasswordController.clear();
                                })
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _login(List<AdminAccount> admins) {
    final name = _nameController.text.trim().toLowerCase();
    final password = _passwordController.text;
    final hash = hashPassword(password);
    final matches = admins.where(
      (admin) => admin.name.toLowerCase() == name && admin.passwordHash == hash,
    );

    setState(() {
      _authenticated = matches.isEmpty ? null : matches.first;
      _error = _authenticated == null ? 'Nom ou mot de passe incorrect' : null;
    });
  }

  Future<void> _createAccount(
    Box<Map> adminsBox,
    List<AdminAccount> admins,
  ) async {
    final name = _nameController.text.trim();
    final password = _passwordController.text;
    final confirmation = _confirmPasswordController.text;

    if (admins.length >= maxAdmins) {
      setState(() => _error = 'Limite de 4 administrateurs atteinte');
      return;
    }

    if (name.length < 2) {
      setState(() => _error = 'Nom administrateur trop court');
      return;
    }

    if (admins.any((admin) => admin.name.toLowerCase() == name.toLowerCase())) {
      setState(() => _error = 'Ce nom administrateur existe déjà');
      return;
    }

    if (password.length < 6) {
      setState(() => _error = 'Mot de passe trop court, 6 caractères minimum');
      return;
    }

    if (password != confirmation) {
      setState(() => _error = 'Les mots de passe ne correspondent pas');
      return;
    }

    final account = AdminAccount(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      passwordHash: hashPassword(password),
    );

    await adminsBox.put(account.id, account.toMap());
    setState(() {
      _authenticated = account;
      _creatingAccount = false;
      _error = null;
      _passwordController.clear();
      _confirmPasswordController.clear();
    });
  }
}
