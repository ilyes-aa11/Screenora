import 'package:flutter/material.dart';
import 'package:screenora/colors.dart';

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
        color: DarkTheme.darkCircle,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: DarkTheme.accent,size: size * 0.6,)
    );
  }
}