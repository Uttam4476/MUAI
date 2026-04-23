import 'package:flutter/material.dart';

import 'package:muai/welcome_page.dart';
import 'package:muai/chat_screen.dart'; // We imported this in a previous step

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Set the title for the app (shows in task switcher)
      title: 'MUAI Multi-AI Chat',
      debugShowCheckedModeBanner: false, // Prevents the debug banner from showing
      // Define the theme for a dark, futuristic look
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: Colors.black, // Default dark background
        // Set up the font based on standard Material 3
        textTheme: const TextTheme(
          // Use light text color for dark background
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white70),
          titleLarge: TextStyle(color: Colors.white),
        ),
      ),

      // ✅ FIX: Use initialRoute and routes map to enable named navigation
      initialRoute: '/', // Start on the root route
      routes: {
        '/': (context) => const WelcomePage(), // Route for the welcome screen
        '/chat': (context) => const ChatScreen(), // Route for the chat screen
      },
    );
  }
}
