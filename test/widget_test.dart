import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:repertoire_chorale/app/choir_repertoire_app.dart';
import 'package:repertoire_chorale/pages/admin_area.dart';

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory hiveDirectory;

  setUpAll(() async {
    hiveDirectory = Directory.systemTemp.createTempSync('choir_hive_test_');
    Hive.init(hiveDirectory.path);
    await Hive.openBox<Map>('songs');
    await Hive.openBox<Map>('admins');
  });

  tearDown(() async {
    await Hive.box<Map>('songs').clear();
    await Hive.box<Map>('admins').clear();
  });

  tearDownAll(() async {
    await Hive.close();
    if (hiveDirectory.existsSync()) {
      hiveDirectory.deleteSync(recursive: true);
    }
  });

  testWidgets('shows the public member repertoire only', (tester) async {
    await tester.pumpWidget(const ChoirRepertoireApp());
    await tester.pumpAndSettle();

    expect(find.text('Répertoire de la Chorale Mont Sinaï'), findsOneWidget);
    expect(find.text('Admin'), findsNothing);
  });

  testWidgets('creates the first administrator account from admin page', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: const AdminArea(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Créer un compte administrateur'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nom administrateur'),
      'Chef de choeur',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Mot de passe'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Confirmer le mot de passe'),
      'secret123',
    );
    await tester.tap(find.text('Créer le compte'));
    await tester.pumpAndSettle();

    expect(find.text('Gestion du répertoire'), findsOneWidget);
    expect(Hive.box<Map>('admins').length, 1);
  });
}
