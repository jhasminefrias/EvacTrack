import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../widgets/app_header.dart';
import 'assistance_screen.dart';
import 'center_map_screen.dart';
import 'dashboard_screen.dart';
import 'evacuee_directory_screen.dart';
import 'register_evacuee_screen.dart';
import 'transfers_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  static const _tabs = [
    (
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: 'Overview',
    ),
    (
      icon: Icons.people_outline,
      activeIcon: Icons.people,
      label: 'Evacuees',
    ),
    (
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment,
      label: 'Registration',
    ),
    (
      icon: Icons.map_outlined,
      activeIcon: Icons.map,
      label: 'Map',
    ),
    (
      icon: Icons.swap_horiz,
      activeIcon: Icons.swap_horiz,
      label: 'Transfers',
    ),
    (
      icon: Icons.favorite_border,
      activeIcon: Icons.favorite,
      label: 'Assistance',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardScreen(onNavigate: _go),
      EvacueeDirectoryScreen(onNavigate: _go),
      RegisterEvacueeScreen(onNavigate: _go),
      const CenterMapScreen(),
      const TransfersScreen(),
      const AssistanceScreen(),
    ];

    return Scaffold(
      appBar: const AppHeader(),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: Container(
            height: 74,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x140F172B),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: _NavTabButton(
                      icon: _tabs[i].icon,
                      activeIcon: _tabs[i].activeIcon,
                      label: _tabs[i].label,
                      selected: _index == i,
                      onTap: () => _go(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavTabButton({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.teal : AppColors.subtle;
    return Material(
      color: selected ? AppColors.tealSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? activeIcon : icon, size: 20, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
