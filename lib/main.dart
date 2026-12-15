import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:l_f_app/firebase_options.dart';

import 'app/app.dart';
import 'app/app_binding.dart';
import 'app/app_initializer.dart';
import 'core/network/push_installation_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const env = String.fromEnvironment('ENV', defaultValue: 'development');
  await AppInitializer.init(env);
  AppBinding().dependencies();
  runApp(const App());

  // Push registration may fail or wait for network access.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_initializeNotifications());
  });
}

Future<void> _initializeNotifications() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final messaging = FirebaseMessaging.instance;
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
    messaging.onRegistered.listen(
      (id) {
        debugPrint('FCM registration succeeded');
        unawaited(Get.find<PushInstallationService>().onRegistered(id));
      },
      onError: (Object error) => debugPrint('FCM registration failed: $error'),
    );

    await messaging.requestPermission();
    await messaging.register();
  } catch (error) {
    debugPrint('Push notifications unavailable: $error');
  }
}
