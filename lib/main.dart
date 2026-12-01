import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/app_binding.dart';
import 'app/app_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const env = String.fromEnvironment('ENV', defaultValue: 'development');

  await AppInitializer.init(env);
  AppBinding().dependencies();
  runApp(const App());
}
