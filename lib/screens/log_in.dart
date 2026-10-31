import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:screenora/widgets/avatars.dart';
import 'package:screenora/widgets/segmented_tab_bar.dart';
import 'package:screenora/widgets/text_input.dart';
import 'package:screenora/widgets/buttons.dart';
import 'package:screenora/widgets/app_bars.dart';

class LogInScreen extends StatelessWidget {
  const LogInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    List<TabItem> tabItems = [
      TabItem(label: 'Personal', icon: Icons.self_improvement),
      TabItem(label: 'Parent', icon: Icons.shield_outlined),
      TabItem(label: 'Child', icon: Icons.auto_awesome),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0E1726),
      appBar: const LogInScreenAppBar(),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 20),
                child: CircularIcon(icon: Icons.spa_rounded, size: 85),
              ),
              const Text(
                'Welcome Back',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 35,
                ),
              ),
              const Text(
                'Choose your account type to log in',
                style: TextStyle(
                  color: Colors.blueGrey,
                  fontWeight: FontWeight.w400,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 15),
              SegmentedTabBar(
                items: tabItems,
                selectedIndex: 0,
                onChanged: (index) {},
              ),
              const SizedBox(height: 15),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 16, bottom: 6),
                  child: Text(
                    'Email',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              CustomTextInput(
                text: 'Enter your email',
                icon: Icons.alternate_email,
                type: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 16, bottom: 6),
                  child: Text(
                    'Password',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              CustomTextInput(
                text: 'Enter your password',
                icon: Icons.key_outlined,
                type: TextInputType.visiblePassword,
              ),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Checkbox(value: false, onChanged: (bool? value) {}),
                      const Text(
                        'Remember this device',
                        style: TextStyle(
                          color: Color.fromARGB(255, 199, 199, 199),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const Row(
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        color: Color(0xFF4ADE9F),
                        size: 17,
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 5, right: 10),
                        child: Text(
                          'Encrypted',
                          style: TextStyle(
                            color: Color(0xFF4ADE9F),
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              PillButton(text: 'Log in to Screenora'),
              const SizedBox(height: 25),
              const Text(
                'OR CONTINUE WITH',
                style: TextStyle(color: Color.fromARGB(255, 143, 173, 189)),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  NarrowButton(
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FaIcon(
                          FontAwesomeIcons.meta,
                          color: Color(0xFF0081FB),
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text('Meta', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  NarrowButton(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ShaderMask(
                          blendMode: BlendMode.srcIn,
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              Color(0xFF4285F4),
                              Color(0xFF34A853),
                              Color(0xFFFBBC05),
                              Color(0xFFEA4335),
                              Color(0xFF4285F4),
                            ],
                          ).createShader(bounds),
                          child: const FaIcon(
                            FontAwesomeIcons.google,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Google',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account?",
                    style: TextStyle(
                      color: Color.fromARGB(255, 199, 199, 199),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/signup'),
                      child: const Text(
                        'Create one',
                        style: TextStyle(color: Color(0xFF4ADE9F)),
                      ),
                    ),
                  ),
                ],
              ),
              // Extra space so the last fields stay visible above the keyboard
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20),
            ],
          ),
        ),
      ),
    );
  }
}
