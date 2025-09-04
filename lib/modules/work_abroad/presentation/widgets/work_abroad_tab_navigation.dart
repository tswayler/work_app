import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WorkAbroadBottomTabNavigation extends StatefulWidget {
  final Widget child;
  const WorkAbroadBottomTabNavigation({super.key, required this.child});

  @override
  State<WorkAbroadBottomTabNavigation> createState() => _WorkAbroadBottomTabNavigationState();
}

class _WorkAbroadBottomTabNavigationState extends State<WorkAbroadBottomTabNavigation> {
  int _currentIndex = 0;

  final tabs = [
    '/work-abroad/home',
    '/work-abroad/jobs',
    '/work-abroad/upload-docs', // ✅ matches your routes
  ];

  void _onTap(int index) {
    if (_currentIndex == index) return; // avoid rebuild when already on tab
    setState(() => _currentIndex = index);
    context.go(tabs[index]);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTap,
        selectedItemColor: cs.primary,
        unselectedItemColor: cs.onSurface.withOpacity(0.6),
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work_outline),
            activeIcon: Icon(Icons.work),
            label: 'Jobs',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
