import 'package:flutter/material.dart';
import 'package:screenora/widgets/bottom_nav_bar.dart';
import 'package:screenora/widgets/app_bars.dart';
import 'package:screenora/widgets/daily_usage_wheel.dart';
import 'package:screenora/colors.dart';
import 'package:screenora/widgets/weekly_usage_chart.dart';

class PersonalDashboardScreen extends StatelessWidget {
  const PersonalDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DarkTheme.background,
      appBar: LoggedInAppBar(screenTitle: 'Dashboard'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 8, bottom: 15),
              alignment: Alignment.centerLeft,
              child: Text(
                'Good Morning, User!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const ScreenTimeCard(
              usageHours: 3,
              quotaHours: 5.0,
              width: double.infinity,
              height: 370,
            ),
            const SizedBox(height: 24),
            WeeklyBalanceCard(
              days: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
              usageHours: [3.2, 4.1, 2.6, 5.2, 4.6, 1.1, 0.8],
              todayIndex: 4,
              
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, '/personal/applimits');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/personal/schedules');
          }
        },
      ),
    );
  }
}

class PersonalAppLimitsScreen extends StatelessWidget {
  const PersonalAppLimitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: LoggedInAppBar(screenTitle: 'App Limits'),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamed(context, '/personal/dashboard');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/personal/schedules');
          }
        },
      ),
    );
  }
}

class PersonalSchedulesScreen extends StatelessWidget {
  const PersonalSchedulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: LoggedInAppBar(screenTitle: 'Schedules'),
      body: Center(child: Text('Personal Schedules')),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushNamed(context, '/personal/dashboard');
          } else if (index == 1) {
            Navigator.pushNamed(context, '/personal/applimits');
          }
        },
      ),
    );
  }
}
