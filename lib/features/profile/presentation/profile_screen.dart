import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../repositories/auth_repository.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAppUserProvider).value;
    if (user == null) return const SizedBox.shrink();
    final themeMode = ref.watch(themeProvider);
    final t = Theme.of(context);
    return Scaffold(
      key: const Key('profile_screen'),
      appBar: AppBar(title: const Text('Profile'), actions: [
        IconButton(
          key: const Key('edit_profile_button'),
          onPressed: () => context.push('/profile/edit'),
          icon: const Icon(Icons.edit_outlined),
          tooltip: 'Edit profile',
        ),
        IconButton(
          key: const Key('logout_button'),
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Logout'),
                content: const Text('Are you sure you want to logout?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Logout'),
                  ),
                ],
              ),
            );
            if (confirmed == true) {
              await ref.read(authControllerProvider.notifier).signOut();
              ref.invalidate(authControllerProvider);
              if (context.mounted) {
                context.go('/login');
              }
            }
          },
          icon: const Icon(Icons.logout),
          tooltip: 'Logout',
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Header Section
        Container(
          alignment: Alignment.center,
          child: CircleAvatar(
            radius: 50,
            backgroundColor: t.colorScheme.primaryContainer,
            backgroundImage:
                user.photoUrl == null ? null : NetworkImage(user.photoUrl!),
            child: user.photoUrl == null
                ? Text(user.fullName.isNotEmpty ? user.fullName[0] : '?',
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: t.colorScheme.onPrimaryContainer))
                : null,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Column(
            children: [
              Text(user.fullName,
                  style: t.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(user.email,
                  style: t.textTheme.bodyMedium
                      ?.copyWith(color: t.colorScheme.outline)),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // Theme Toggle Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.palette_outlined, color: t.colorScheme.primary),
                    const SizedBox(width: 12),
                    Text('Appearance', style: t.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('Auto'),
                        icon: Icon(Icons.brightness_auto),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (Set<ThemeMode> selected) {
                      ref
                          .read(themeProvider.notifier)
                          .setThemeMode(selected.first);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),
        if (user.bio != null && user.bio!.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.description_outlined,
                          color: t.colorScheme.primary),
                      const SizedBox(width: 12),
                      Text('Bio', style: t.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(user.bio!, style: t.textTheme.bodyMedium),
                ],
              ),
            ),
          ),

        const SizedBox(height: 16),
        if (user.skills.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.star_outline, color: t.colorScheme.primary),
                      const SizedBox(width: 12),
                      Text('Skills', style: t.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: user.skills
                        .map((s) => Chip(
                              label: Text(s),
                              backgroundColor: t.colorScheme.primaryContainer,
                              labelStyle: TextStyle(
                                color: t.colorScheme.onPrimaryContainer,
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
      ]),
    );
  }
}
