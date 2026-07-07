import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter20260706/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Android: make status bar and navigation bar transparent/dark-themed
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light, // white icons on dark background
    systemNavigationBarColor: Color(0xFF0B0914),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Lock orientation to portrait mode for phone
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    runApp(const MathMasterApp());
  });
}

class MathMasterApp extends StatelessWidget {
  const MathMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Math Master',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0914),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
