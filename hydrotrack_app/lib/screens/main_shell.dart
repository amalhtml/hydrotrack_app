import 'package:flutter/material.dart';

import '../theme/aquapulse_theme.dart';
import '../widgets/quick_log_sheet.dart';
import 'achievements_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'water_logging_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  final pages = const [
    HomeScreen(),
    WaterLoggingScreen(),
    HistoryScreen(),
    AchievementsScreen(),
    ProfileScreen(),
  ];

  Future<void> _openQuickLog() async {
    final openFullLog = await showQuickLogSheet(context);
    if (openFullLog && mounted) {
      setState(() => index = 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          height: 64,
          decoration: BoxDecoration(
            color: AquaPulseColors.mist,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AquaPulseColors.oceanLight),
            boxShadow: const [
              BoxShadow(color: Color(0x2200363B), blurRadius: 12),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavItem(
                icon: Icons.water_drop,
                selected: index == 0,
                onTap: () => setState(() => index = 0),
              ),
              _NavItem(
                icon: Icons.bar_chart,
                selected: index == 2,
                onTap: () => setState(() => index = 2),
              ),
              Transform.translate(
                offset: const Offset(0, -18),
                child: GestureDetector(
                  onTap: _openQuickLog,
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AquaPulseColors.ocean,
                      border: Border.all(color: AquaPulseColors.mist, width: 4),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 30),
                  ),
                ),
              ),
              _NavItem(
                icon: Icons.emoji_events,
                selected: index == 3,
                onTap: () => setState(() => index = 3),
              ),
              _NavItem(
                icon: Icons.pets,
                selected: index == 4,
                onTap: () => setState(() => index = 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: 28,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? AquaPulseColors.seafoamPale : Colors.transparent,
        ),
        child: Icon(
          icon,
          color: selected ? AquaPulseColors.ocean : AquaPulseColors.oceanDark,
        ),
      ),
    );
  }
}
