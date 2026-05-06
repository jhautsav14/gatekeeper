import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final Color textColor; // Added to control the color!

  const ChatBubble({
    super.key,
    required this.message,
    this.textColor = Colors.black87, // Defaults to black
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor, // Dynamic color applied here
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        ClipPath(
          clipper: _TriangleClipper(),
          child: Container(
            color: Colors.white,
            height: 6,
            width: 20,
          ),
        ),
      ],
    );
  }
}

class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width / 2, size.height);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}