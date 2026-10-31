import 'package:flutter/material.dart';

class TabItem {
  final String label;
  final IconData icon;

  const TabItem({required this.label, required this.icon});
}

class SegmentedTabBar extends StatelessWidget {
  final List<TabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const SegmentedTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
  });

  static const _barColor = Color(0xFF050B14);
  static const _pillColor = Color(0xFF232B3E);
  static const _activeColor = Color(0xFF3DDC97);
  static const _inactiveColor = Color(0xFFB8C0CC);

  @override
  Widget build(BuildContext context) {
    final count = items.length;
    // Maps index 0..n-1 to alignment -1..1
    final alignX = count == 1 ? 0.0 : -1 + (2 * selectedIndex / (count - 1));

    return Container(
      height: 88,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: _barColor,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        children: [
          // Sliding pill
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: Alignment(alignX, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: _pillColor,
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ),

          // Tabs
          Row(
            children: List.generate(count, (index) {
              final item = items[index];
              final selected = index == selectedIndex;
              final color = selected ? _activeColor : _inactiveColor;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, color: color, size: 28),
                      const SizedBox(height: 6),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          color: color,
                          fontSize: 16,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                        child: Text(item.label),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}