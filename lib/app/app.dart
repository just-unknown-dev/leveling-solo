import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root application widget.
class LevelingSoloApp extends StatefulWidget {
  const LevelingSoloApp({super.key});

  @override
  State<LevelingSoloApp> createState() => _LevelingSoloAppState();
}

class _LevelingSoloAppState extends State<LevelingSoloApp> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'LevelingSolo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: _router,
    );
  }
}
