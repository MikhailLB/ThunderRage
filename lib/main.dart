import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme.dart';
import 'screens/loading_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Orientation is intentionally left unlocked here so the loading screen can
  // adapt to both portrait and landscape. The game itself locks to portrait
  // once loading finishes (see LoadingScreen).
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const ThunderRageApp());
}

class ThunderRageApp extends StatelessWidget {
  const ThunderRageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Thunder Rage',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const LoadingScreen(),
    );
  }
}
