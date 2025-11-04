import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart'; 
import 'home_screen.dart'; 

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}


class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();


    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);


    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );


    _animationController.forward();


    _navigationTimer = Timer(const Duration(seconds: 2), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    });
  }

  @override
  void dispose() {

    _animationController.dispose();
    _navigationTimer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // --- NEW: Get Screen Size ---
    final screenSize = MediaQuery.of(context).size;
    final double screenHeight = screenSize.height;
    final double screenWidth = screenSize.width;

    // --- NEW: Define Responsive Sizes ---
    final double imageSize = screenWidth * 0.3; // 30% of screen width
    final double titleFontSize = screenWidth * 0.08; // 8% of screen width
    final double topSpacing = screenHeight * 0.03; // 3% of screen height
    final double bottomSpacing = screenHeight * 0.05; // 5% of screen height
    final double loaderSize = screenWidth * 0.06; // 6% of screen width


    return Scaffold(
      body: Container(
        // --- This is the new background gradient ---
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2E3192), // A deep professional blue
              Color(0xFF1BFFFF), // A vibrant cyan/task accent
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 1.0],
            tileMode: TileMode.clamp,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/todo logo.png', 
                  height: imageSize, // <-- Responsive
                  width: imageSize, 
                  fit: BoxFit.contain,
                ),
                SizedBox(height: topSpacing), 
                Text(
                  "Task Management",
                  style: TextStyle(
                    fontSize: titleFontSize, 
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2, 
                    shadows: const [ // Add a subtle shadow for depth
                      Shadow(
                        blurRadius: 10.0,
                        color: Color.fromRGBO(0, 0, 0, 0.3),
                        offset: Offset(2.0, 2.0),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: bottomSpacing), // <-- Responsive
                SizedBox(
                  width: loaderSize, // <-- Responsive
                  height: loaderSize, // <-- Responsive
                  child: const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3, // Slightly thinner
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

