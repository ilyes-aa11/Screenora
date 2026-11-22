import 'package:flutter/material.dart';
import 'package:screenora/colors.dart';

class NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const NavBarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? DarkTheme.accent : DarkTheme.inactiveColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardNavItem extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;
  const DashboardNavItem({super.key, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) => NavBarItem(
        icon: Icons.data_usage_rounded,
        label: 'Dashboard',
        isSelected: isSelected,
        onTap: onTap,
      );
}

class AppLimitsNavItem extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;
  const AppLimitsNavItem({super.key, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) => NavBarItem(
        icon: Icons.timer_outlined,
        label: 'App Limits',
        isSelected: isSelected,
        onTap: onTap,
      );
}

class SchedulesNavItem extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;
  const SchedulesNavItem({super.key, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) => NavBarItem(
        icon: Icons.edit_calendar_outlined,
        label: 'Schedules',
        isSelected: isSelected,
        onTap: onTap,
      );
}


class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: DarkTheme.bottomNavBarBackground,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              DashboardNavItem(
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              AppLimitsNavItem(
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              SchedulesNavItem(
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}