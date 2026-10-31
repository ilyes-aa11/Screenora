import 'package:flutter/material.dart';

class CircularIcon extends StatelessWidget {
  final IconData icon;
  final double size;

  const CircularIcon({super.key, required this.icon, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container( 
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Color(0xFF232B3E),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Color(0xFF3DDC97),size: size * 0.6,)
    );
  }
}