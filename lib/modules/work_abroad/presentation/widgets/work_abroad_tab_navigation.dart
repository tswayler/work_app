import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WorkAbroadBottomTabNavigation extends StatefulWidget {
  final Widget child;
  const WorkAbroadBottomTabNavigation({super.key, required this.child});

  @override
  State<WorkAbroadBottomTabNavigation> createState() =>
      _WorkAbroadBottomTabNavigationState();
}

class _WorkAbroadBottomTabNavigationState
    extends State<WorkAbroadBottomTabNavigation> {
  final tabs = const [
    '/work-abroad/home',
    '/work-abroad/guide',
    '/work-abroad/upload-docs',
  ];

  int _indexFromLocation(String location) {
    final index = tabs.indexWhere((path) => location.startsWith(path));
    return index == -1 ? 0 : index;
  }

  void _onTap(int index) {
    context.go(tabs[index]);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // ✅ Correct way to get current location
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _indexFromLocation(location);

    return Scaffold(
      body: widget.child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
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
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: 'Guide',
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
