import 'package:flutter/material.dart';

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path_0 = Path();
    path_0.moveTo(size.width * -0.0000000, size.height * 0.0014353);
    path_0.lineTo(size.width * -0.0008333, size.height * 1.0047430);
    path_0.lineTo(size.width * 0.0008333, size.height * 1.0047430);
    path_0.quadraticBezierTo(size.width * 0.3014333, size.height * 0.6916857,
        size.width * 0.4952583, size.height * 0.6963143);
    path_0.quadraticBezierTo(size.width * 0.6866083, size.height * 0.6851429,
        size.width, size.height * 1.0090490);
    path_0.lineTo(size.width * 0.9991667, 0);

    path_0.close();
    return path_0;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return false;
  }
}

class HomeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path_0 = Path();
    path_0.moveTo(size.width * 0.0008333, size.height * 0.0028571);
    path_0.lineTo(0, size.height);
    path_0.quadraticBezierTo(size.width * 0.0112500, size.height * 0.9125000,
        size.width * 0.1400000, size.height * 0.8300000);
    path_0.cubicTo(
        size.width * 0.2583333,
        size.height * 0.7650000,
        size.width * 0.4008333,
        size.height * 0.7721429,
        size.width * 0.4966667,
        size.height * 0.7671429);
    path_0.cubicTo(
        size.width * 0.6070833,
        size.height * 0.7717857,
        size.width * 0.7754167,
        size.height * 0.7539286,
        size.width * 0.8641667,
        size.height * 0.8242857);
    path_0.quadraticBezierTo(size.width * 0.9658333, size.height * 0.9017857,
        size.width, size.height * 1.0014286);
    path_0.lineTo(size.width * 0.9991667, size.height * 0.0042857);

    path_0.close();
    return path_0;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return false;
  }
}
