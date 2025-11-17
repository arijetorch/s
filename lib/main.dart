import 'package:app/Choice-Screen/choice.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AnimatedSplashScreen(
        splash: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset("assets/splash/animated.json",
                width: double.infinity, fit: BoxFit.cover),
          ],
        ),
        splashIconSize: 850,
        nextScreen: Choice(),
        duration: 4500,
        backgroundColor: const Color.fromARGB(255, 93, 36, 185),
        splashTransition: SplashTransition.fadeTransition,
      ),
    );
  }
}
