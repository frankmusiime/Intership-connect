import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _S();
}

class _S extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _i = 0;

  final pages = const [
    _Page('Discover internships', 'Find verified internships from ALU student-led startups.', Icons.search),
    _Page('Apply in one tap', 'Reuse your CV, portfolio and skills across applications.', Icons.send),
    _Page('Get hired', 'Chat with founders and track every application.', Icons.workspace_premium),
  ];

  @override
  Widget build(BuildContext context) {
    final last = _i == pages.length - 1;
    return Scaffold(body: SafeArea(child: Column(children: [
      Expanded(child: PageView.builder(
        controller: _ctrl, onPageChanged: (i) => setState(() => _i = i),
        itemCount: pages.length, itemBuilder: (_, i) => pages[i],
      )),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(pages.length,
        (i) => AnimatedContainer(duration: const Duration(milliseconds: 200),
          width: i == _i ? 24 : 8, height: 8, margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8),
            color: i == _i ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surfaceContainerHighest)))),
      Padding(padding: const EdgeInsets.all(24), child: SizedBox(width: double.infinity,
        child: FilledButton(onPressed: () {
          if (last) { context.go('/role'); } else { _ctrl.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.ease); }
        }, child: Text(last ? 'Get started' : 'Next')))),
    ])));
  }
}

class _Page extends StatelessWidget {
  final String title; final String subtitle; final IconData icon;
  const _Page(this.title, this.subtitle, this.icon);
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(padding: const EdgeInsets.all(32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 96, color: t.colorScheme.primary),
        const SizedBox(height: 32),
        Text(title, style: t.textTheme.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Text(subtitle, textAlign: TextAlign.center,
          style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.outline)),
      ]));
  }
}
