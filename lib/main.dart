import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/choir_repertoire_app.dart';
import 'core/app_constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await Hive.initFlutter();
  await Hive.openBox<Map>(songsBoxName);
  await Hive.openBox<Map>(adminsBoxName);
  runApp(const ChoirRepertoireApp());
}
