import 'package:flutter/material.dart';
import 'package:screenora/widgets/avatars.dart';
import 'package:screenora/colors.dart';
import 'package:screenora/widgets/buttons.dart';

class LogInScreenAppBar extends StatelessWidget implements PreferredSizeWidget {
  const LogInScreenAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: DarkTheme.background,
      leadingWidth: 180,
      leading: Row(
        children: [
          Container(
            margin: EdgeInsets.only(left: 5),
            child: CircularIcon(icon: Icons.access_time, size: 45),
          ),
          SizedBox(width: 7),
          Text(
            "Screenora",
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight(500),
            ),
          ),
        ],
      ),
      actions: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              margin: EdgeInsets.only(right: 10),
              child: Text(
                'TAKE CONTROL',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(right: 10),
              child: Text(
                'OF YOUR SCREENTIME',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class LoggedInAppBar extends StatelessWidget implements PreferredSizeWidget {
  
  final String screenTitle;
  
  LoggedInAppBar({
    super.key,
    required String screenTitle,
  }) : screenTitle = screenTitle.toUpperCase();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: DarkTheme.background,
      leadingWidth: 160,
      leading: Row(
        children: [
          Container(
            margin: EdgeInsets.only(left: 5),
            child: CircularIcon(icon: Icons.access_time, size: 45),
          ),
          SizedBox(width: 7),
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Screenora",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight(600),
                ),
              ),
              Text(
                screenTitle,
                style: TextStyle(
                  color: DarkTheme.accent,
                  fontSize: 13,
                  fontWeight: FontWeight(500) 
                ),
              )
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ThemeButton(),
              SizedBox(width: 5),
              ElevatedButton(
                onPressed: () {},
                style: ButtonStyle(
                  backgroundColor:
                      WidgetStatePropertyAll<Color?>(DarkTheme.background),
                ),
                child: Icon(
                  Icons.notifications_outlined,
                  color: const Color.fromARGB(255, 172, 207, 225),
                ),
              ),
              SizedBox(width: 5),
              CircleAvatar(
                radius: 14,
                backgroundImage: AssetImage('assets/pfp.jpeg'),
              ),
            ],
          ),
        )
      ],
    );
  }
  
}