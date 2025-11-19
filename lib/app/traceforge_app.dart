import 'package:flutter/material.dart';

import '../screens/doc_view_screen.dart';
import '../screens/generator_screen.dart';
import '../screens/home_screen.dart';

class TraceForgeApp extends StatelessWidget {
  const TraceForgeApp({super.key});

  ThemeData _buildTheme() {
    const primary = Color(0xFF00ff41);
    const secondary = Color(0xFF00d4ff);
    const surface = Color(0xFF1a1f3a);
    const background = Color(0xFF0a0e27);

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
        background: background,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: primary),
        bodyMedium: TextStyle(color: Color(0xFFa0a0a0)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TraceForge',
      theme: _buildTheme(),
      initialRoute: HomeScreen.routeName,
      routes: {
        HomeScreen.routeName: (context) => const HomeScreen(),
        GeneratorScreen.routeName: (context) => const GeneratorScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == DocViewScreen.routeName &&
            settings.arguments is DocViewArgs) {
          final args = settings.arguments! as DocViewArgs;
          return MaterialPageRoute(
            builder: (context) => DocViewScreen(args: args),
          );
        }
        return null;
      },
    );
  }
}
