import 'package:flutter/material.dart';

import 'app/app.dart';
import 'app/di/service_locator.dart';
import 'core/env/app_env.dart';
import 'core/firebase/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load runtime environment variables from .env (if present).
  await AppEnv.load();

  // Initialize Firebase if configured; otherwise the app runs local-only.
  await FirebaseBootstrap.init();

  // Wire up storage, database, services and feature controllers.
  await setupServiceLocator();

  runApp(const LevelingSoloApp());
}
