import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../repositories/auth_repository.dart';
import '../../../repositories/startup_repository.dart';
import '../../../repositories/internship_repository.dart';
import '../../../repositories/application_repository.dart';
import '../../../models/application.dart';
import '../../../models/internship.dart';
import '../../../models/startup.dart';
import '../../../shared/widgets/empty_state.dart';

final founderStartupsProvider = StreamProvider.autoDispose((ref) async* {
  final user = await ref.watch(currentAppUserProvider.future);
  if (user == null) {
    yield <Startup>[];
    return;
  }
  yield* ref.read(startupRepositoryProvider).watchByFounder(user.uid);
});

final founderInternshipsProvider = StreamProvider.autoDispose((ref) async* {
  final user = await ref.watch(currentAppUserProvider.future);
  if (user == null) {
    yield <Internship>[];
    return;
  }
  yield* ref.read(internshipRepositoryProvider).watchByFounder(user.uid);
});

final founderApplicationsProvider = StreamProvider.autoDispose((ref) async* {
  final user = await ref.watch(currentAppUserProvider.future);
  if (user == null) {
    yield <Application>[];
    return;
  }
  yield* ref.read(applicationRepositoryProvider).watchByFounder(user.uid);
});

class StartupDashboard extends ConsumerWidget {
  const StartupDashboard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startups = ref.watch(founderStartupsProvider);
    final internships = ref.watch(founderInternshipsProvider);
    final apps = ref.watch(founderApplicationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Startup Dashboard'), actions: [
        IconButton(
            tooltip: 'Manage internships',
            onPressed: () => context.push('/startup/internships'),
            icon: const Icon(Icons.list_alt_outlined)),
        IconButton(
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.notifications_outlined)),
        IconButton(
            onPressed: () => context.push('/chats'),
            icon: const Icon(Icons.chat_bubble_outline)),
      ]),
      body: startups.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.rocket_launch_outlined,
              title: 'Register your startup',
              subtitle: 'Submit a verification request to post internships.',
              action: Column(mainAxisSize: MainAxisSize.min, children: [
                FilledButton(
                    onPressed: () => context.push('/startup/register'),
                    child: const Text('Register startup')),
                const SizedBox(height: 12),
                OutlinedButton(
                    onPressed: () => context.push('/startup/internships'),
                    child: const Text('Manage internships')),
              ]),
            );
          }
          return DefaultTabController(
            length: list.length,
            child: Scaffold(
              appBar: TabBar(
                tabs: [for (final s in list) Tab(text: s.name)],
              ),
              body: TabBarView(
                children: [
                  for (final startup in list)
                    ListView(padding: const EdgeInsets.all(16), children: [
                      _StatusBanner(startup: startup),
                      const SizedBox(height: 16),
                      if (startup.status == StartupStatus.approved) ...[
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => context.push('/startup/post'),
                                icon: const Icon(Icons.add_circle_outline),
                                label: const Text('Post internship'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    context.push('/startup/internships'),
                                icon: const Icon(Icons.list_alt_outlined),
                                label: const Text('Manage posts'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      Row(children: [
                        _Stat(
                            label: 'Internships',
                            value: internships.value
                                    ?.where((i) => i.startupId == startup.id)
                                    .length ??
                                0),
                        const SizedBox(width: 8),
                        _Stat(
                            label: 'Applicants',
                            value: apps.value
                                    ?.where((a) => a.startupId == startup.id)
                                    .length ??
                                0),
                        const SizedBox(width: 8),
                        _Stat(
                            label: 'Accepted',
                            value: apps.value
                                    ?.where((a) =>
                                        a.startupId == startup.id &&
                                        a.status.value == 'accepted')
                                    .length ??
                                0),
                      ]),
                      const SizedBox(height: 16),
                      Text('Your internships',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      internships.when(
                        data: (allInternships) {
                          final startupInternships = allInternships
                              .where((i) => i.startupId == startup.id)
                              .toList();
                          return startupInternships.isEmpty
                              ? const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text('No internships yet.'))
                              : Column(children: [
                                  for (final i in startupInternships)
                                    Card(
                                        child: ListTile(
                                      title: Text(i.title),
                                      subtitle: Text(
                                          '${apps.value?.where((a) => a.internshipId == i.id).length ?? 0} applicants · ${i.status.name}'),
                                      trailing: const Icon(Icons.chevron_right),
                                      onTap: () => context.push(
                                          '/startup/applicants?id=${i.id}'),
                                    )),
                                ]);
                        },
                        error: (e, _) => Text('$e'),
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                      ),
                    ]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final Startup startup;
  const _StatusBanner({required this.startup});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Color bg;
    String text;
    switch (startup.status) {
      case StartupStatus.pending:
        bg = cs.tertiaryContainer;
        text = 'Pending verification';
        break;
      case StartupStatus.approved:
        bg = cs.primaryContainer;
        text = 'Verified';
        break;
      case StartupStatus.rejected:
        bg = cs.errorContainer;
        text = 'Rejected: ${startup.rejectionReason ?? ""}';
        break;
      case StartupStatus.suspended:
        bg = cs.errorContainer;
        text = 'Suspended';
        break;
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        const Icon(Icons.verified_user_outlined),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Expanded(
        child: Card(
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Text('$value', style: t.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(label, style: t.textTheme.bodySmall),
                ]))));
  }
}
