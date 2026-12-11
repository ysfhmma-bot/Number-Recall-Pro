import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'controllers/progress_controller.dart';
import 'services/progress_service.dart';
import 'theme/app_theme.dart';
import 'views/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final progressService = await ProgressService.create();

  runApp(
    ProviderScope(
      overrides: [
        progressServiceProvider.overrideWithValue(progressService),
      ],
      child: const NumberRecallProApp(),
    ),
  );
}

class NumberRecallProApp extends StatelessWidget {
  const NumberRecallProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Number Recall Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const SplashScreen(),
    );
  }
}
