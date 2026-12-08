import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/firebase_options.dart';

import 'app/app.dart';
import 'app/app_binding.dart';
import 'app/app_initializer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onMessage.listen((message) {
    debugPrint(
      'Foreground notification: '
      '${message.notification?.title} — ${message.notification?.body}',
    );
  });
  final messaging = FirebaseMessaging.instance;
  messaging.onRegistered.listen(
    (installationId) {
      debugPrint('FCM INSTALLATION ID: $installationId');
    },
    onError: (error) {
      debugPrint('FCM registration failed: $error');
    },
  );

  await messaging.requestPermission();
  await messaging.register();

  const env = String.fromEnvironment('ENV', defaultValue: 'development');

  await AppInitializer.init(env);
  AppBinding().dependencies();
  runApp(const App());

  FirebaseMessaging.onMessage.listen((message) {
    final title = message.notification?.title;
    final body = message.notification?.body;

    if (title == null && body == null) return;

    Get.snackbar(
      title ?? 'Notification',
      body ?? '',
      snackPosition: SnackPosition.TOP,
    );
  });
}
