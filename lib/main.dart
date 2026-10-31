import 'package:flutter/material.dart';
import 'package:screenora/screens/log_in.dart';
import 'package:screenora/screens/sign_up.dart';
import 'package:screenora/widgets/app_bars.dart';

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
    );
  }
}