import 'package:flutter/material.dart';
import 'package:screenora/colors.dart';

class PillButton extends StatelessWidget {
  final Color color;
  final String text;
  final Color textColor;

  const PillButton({
    super.key,
    required this.text,
    this.color = const Color(0xFF4ADE9F),
    this.textColor = Colors.black
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: textColor,
            fontSize: 20
          ),
        ),
      ),
    );
  }
}

class NarrowButton extends StatelessWidget {
  final Widget child;
  final Color color;

  NarrowButton({
    super.key,
    required this.child,
    this.color = const Color(0xFF111A2B)
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      height: 50,
      child: ElevatedButton(
        onPressed: () {}, 
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: child,
      ),
    );
  }
}

class ThemeButton extends StatefulWidget {
  ThemeButton({super.key});

  @override
  State<ThemeButton> createState() => _ThemeButtonState();
}

class _ThemeButtonState extends State<ThemeButton> {
  bool darkMode = true; // variable for defining the light theme mode of the application

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        darkMode = !darkMode;
        setState(() {});
      },
      style: ButtonStyle(
        backgroundColor:
            WidgetStatePropertyAll<Color?>(DarkTheme.background),
      ),
      child: Icon(
        darkMode ? Icons.dark_mode_outlined:Icons.light_mode_outlined,
        color: const Color.fromARGB(255, 172, 207, 225),
      ),
    );
  }
}