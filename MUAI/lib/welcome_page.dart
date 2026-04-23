import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Define the gradient colors for the button based on your image
    final Color startColor = Color(0xFF8E2DE2); // A vibrant purple
    final Color endColor = Color(0xFFFFA64D);   // A bright orange

    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Image
          Positioned.fill(
            child: Image.asset(
              'images/backimage.jpg', // Using backimage.jpg as per your query
              fit: BoxFit.cover,
            ),
          ),

          // 2. Content - Wrapped in SafeArea (Now receives taps)
          SafeArea(
            child: Column( // Use Column to arrange items vertically
              children: [
                // Top content (Welcome Text) - Pushed to top/center by Spacer
                Expanded( // Use Expanded to give the text area flexibility
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Welcome to MUAI!',
                          style: TextStyle(
                            fontSize: 30,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                blurRadius: 15.0,
                                color: Colors.black.withOpacity(1.0),
                                offset: Offset(0, 0),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Tap "Let\'s Start" to choose your AI model.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // "Let's Start" Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 30.0),
                  child: InkWell( // InkWell provides tap feedback
                    onTap: () {
                      // ✅ CORRECTED NAVIGATION: Using the route name '/chat' defined in main.dart
                      Navigator.pushNamed(context, '/chat');
                    },
                    child: Container(
                      width: double.infinity, // Makes the button full width within padding
                      height: 55, // Fixed height for the button
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [startColor, endColor],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(30.0), // Rounded corners
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            spreadRadius: 2,
                            blurRadius: 10,
                            offset: Offset(0, 5), // changes position of shadow
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          'Let\'s Start',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
