import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:screenora/widgets/avatars.dart';
import 'package:screenora/widgets/segmented_tab_bar.dart';
import 'package:screenora/widgets/text_input.dart';
import 'package:screenora/widgets/buttons.dart';
import 'package:screenora/widgets/app_bars.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  static const Color accent = Color(0xFF4ADE9F);
  static const Color labelColor = Color.fromARGB(255, 143, 173, 189);
  static const Color bodyText = Color.fromARGB(255, 199, 199, 199);

  Widget _fieldLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, bottom: 6),
        child: Text(
          text,
          style: const TextStyle(
            color: labelColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _strengthBars() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: List.generate(
              4,
              (i) => Expanded(
                child: Container(
                  height: 3,
                  margin: EdgeInsets.only(right: i == 3 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A2438),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'At least 8 chars with letters & numbers',
                style: TextStyle(color: labelColor, fontSize: 11),
              ),
              Row(
                children: [
                  Icon(Icons.shield_outlined, color: accent, size: 12),
                  SizedBox(width: 4),
                  Text(
                    'Private',
                    style: TextStyle(color: accent, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Expanded(child: Divider(color: Color(0xFF1A2438))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              text,
              style: const TextStyle(
                color: labelColor,
                fontSize: 12,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const Expanded(child: Divider(color: Color(0xFF1A2438))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<TabItem> tabItems = [
      TabItem(label: 'Personal', icon: Icons.self_improvement),
      TabItem(label: 'Parent', icon: Icons.shield_outlined),
      TabItem(label: 'Child', icon: Icons.auto_awesome),
    ];

    return Scaffold(
      appBar: const LogInScreenAppBar(),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: Color(0xFF0E1726)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 20),
                child: CircularIcon(icon: Icons.spa_rounded, size: 85),
              ),
              const SizedBox(height: 8),
              const Text(
                'Begin your journey',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 35,
                ),
              ),
              const SizedBox(height: 6),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Choose your account type to set up mindful digital boundaries and intentional screen habits.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              SegmentedTabBar(
                items: tabItems,
                selectedIndex: 0,
                onChanged: (index) {},
              ),
              const SizedBox(height: 15),

              // Full name
              _fieldLabel('FULL NAME'),
              CustomTextInput(
                text: 'Alex Rivera',
                icon: Icons.person_outline,
                type: TextInputType.name,
              ),
              const SizedBox(height: 10),

              // Email
              _fieldLabel('EMAIL ADDRESS'),
              CustomTextInput(
                text: 'alex@domain.com',
                icon: Icons.mail_outline,
                type: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),

              // Password
              _fieldLabel('MASTER PASSWORD'),
              CustomTextInput(
                text: 'Create strong password',
                icon: Icons.key_outlined,
                type: TextInputType.visiblePassword,
              ),
              const SizedBox(height: 8),
              _strengthBars(),
              const SizedBox(height: 15),

              // Terms
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(value: false, onChanged: (bool? value) {}),
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Text.rich(
                          TextSpan(
                            style: TextStyle(color: bodyText, fontSize: 13),
                            children: [
                              TextSpan(text: "I accept Screenora's "),
                              TextSpan(
                                text: 'Terms of Service',
                                style: TextStyle(color: accent),
                              ),
                              TextSpan(
                                text: ' and confirm adherence to mindful screen safety protocols.',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),

              PillButton(text: 'Create Screenora Account'),
              const SizedBox(height: 25),

              _divider('OR SIGN UP WITH'),
              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  NarrowButton(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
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

              // Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have a Screenora account?',
                    style: TextStyle(
                      color: bodyText,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/login'),
                      child: const Text(
                        'Log in',
                        style: TextStyle(color: accent),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
