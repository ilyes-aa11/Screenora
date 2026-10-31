import 'package:flutter/material.dart';

class CustomTextInput extends StatelessWidget {
  final String text;
  final IconData icon;
  final TextInputType type;

  const CustomTextInput({
    super.key,
    required this.text,
    required this.icon,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      keyboardType: type,
      obscureText: (type == TextInputType.visiblePassword) ? true:false,
      decoration: InputDecoration(
        hintText: text,
        prefixIcon: Icon(icon, color: Colors.white),
        filled: true,
        fillColor: Color(0xFF050B18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: BorderSide.none,
        ),
      ),
      style: TextStyle(
        color: Colors.white,
      ),
    );
  }
}