import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app.dart';

/// LensBD — Flutter Camera App
/// by Md Rabbi Rayhan.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const LensBDApp());
}
