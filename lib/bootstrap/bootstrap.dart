import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../core/di/injection_container.dart';
import '../firebase_options.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  await initServiceLocator();
}
