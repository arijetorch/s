import 'package:app/Choice-Screen/colors.dart';
import 'package:app/SignIn-Screen/SignIn.dart';
import 'package:app/signup.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Choice extends StatefulWidget {
  const Choice({super.key});

  @override
  State<Choice> createState() => _ChoiceState();
}

class _ChoiceState extends State<Choice> with SingleTickerProviderStateMixin {
  bool isLoading = false;
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
// yotubersuper46@gmail.com
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => SignIn()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToSignIn() {
    _controller.forward();
  }

  void _navigateToSignup() async {
    setState(() => isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() => isLoading = false);
    Navigator.push(context, MaterialPageRoute(builder: (context) => SignUp()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 118, 29, 227),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 450),
              Padding(
                padding: const EdgeInsets.only(left: 20.0),
                child: Text(
                  "The Best App\nfor an Opportunity",
                  style: GoogleFonts.poppins(
                    fontSize: 42.0,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 240, 233, 233),
                  ),
                ),
              ),
              const SizedBox(height: 40.0),
              Padding(
                padding: const EdgeInsets.only(left: 35.0),
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _scaleAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _navigateToSignIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kbuttoncolors,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 140, vertical: 25),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 10,
                              shadowColor: Colors.black.withOpacity(0.5),
                            ),
                            child: Text(
                              "Sign In",
                              style: GoogleFonts.abel(
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8.0),
                    TextButton(
                      onPressed: isLoading ? null : _navigateToSignup,
                      child: Text(
                        "Create an Account",
                        style: TextStyle(
                          color: ktextColor2,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
          Positioned(
            top: 324.0,
            left: 156.0,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 500),
              opacity: 1.0,
              child: Image.asset(
                'assets/blush/sitting.png',
                height: 220.0,
                width: 270.0,
              ),
            ),
          ),
          if (isLoading)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: isLoading ? 1.0 : 0.0,
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: CircularProgressIndicator(
                    color: kbackgroundColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
