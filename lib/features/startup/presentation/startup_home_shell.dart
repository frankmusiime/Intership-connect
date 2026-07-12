import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class StartupHomeShell extends StatelessWidget {
  final Widget child;
  const StartupHomeShell({super.key, required this.child});

  static const _items = [
    ('/startup', Icons.dashboard_outlined, Icons.dashboard, 'Home'),
    ('/startup/post', Icons.add_circle_outline, Icons.add_circle, 'Post'),
    ('/startup/profile', Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    final idx = _items.indexWhere((e) => loc.startsWith(e.$1)).clamp(0, _items.length - 1);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (i) => context.go(_items[i].$1),
        destinations: [
          for (final i in _items)
            NavigationDestination(icon: Icon(i.$2), selectedIcon: Icon(i.$3), label: i.$4),
        ],
      ),
    );
  }
}
