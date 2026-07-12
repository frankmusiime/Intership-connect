import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminHomeShell extends StatelessWidget {
  final Widget child;
  const AdminHomeShell({super.key, required this.child});

  static const _items = [
    ('/admin', Icons.dashboard_outlined, Icons.dashboard, 'Home'),
    ('/admin/startups', Icons.apartment_outlined, Icons.apartment, 'Startups'),
    ('/admin/profile', Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    final idx = _items.indexWhere((item) {
      if (item.$1 == '/admin') return loc == '/admin';
      return loc.startsWith(item.$1);
    }).clamp(0, _items.length - 1);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => context.go(_items[i].$1),
        destinations: [
          for (final item in _items)
            NavigationDestination(
              icon: Icon(item.$2),
              selectedIcon: Icon(item.$3),
              label: item.$4,
            ),
        ],
      ),
    );
  }
}
