import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class StudentHomeShell extends StatelessWidget {
  final Widget child;
  const StudentHomeShell({super.key, required this.child});

  static const _items = [
    ('/student', Icons.home_outlined, Icons.home, 'Home'),
    ('/student/search', Icons.search, Icons.search, 'Search'),
    ('/student/applications', Icons.assignment_outlined, Icons.assignment, 'Apps'),
    ('/student/bookmarks', Icons.bookmark_outline, Icons.bookmark, 'Saved'),
    ('/student/profile', Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final loc = GoRouterState.of(context).matchedLocation;
    final idx = _items.indexWhere((e) => e.$1 == loc).clamp(0, _items.length - 1);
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
