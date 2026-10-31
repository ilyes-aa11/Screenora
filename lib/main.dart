import 'package:flutter/material.dart';
import 'package:screenora/screens/log_in.dart';
import 'package:screenora/screens/sign_up.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Screenora',
      home: LogInScreen(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/login': (context) => const LogInScreen(),
        '/signup': (context) => const SignUpScreen(),
      },
    );
  }
}
