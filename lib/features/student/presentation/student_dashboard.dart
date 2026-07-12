import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/application.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/internship_repository.dart';
import '../../../repositories/application_repository.dart';
import '../../../shared/widgets/internship_card.dart';
import '../../../shared/widgets/loading_skeleton.dart';
import '../../../shared/widgets/empty_state.dart';

final recommendedProvider = FutureProvider.autoDispose((ref) async {
  final user = await ref.watch(currentAppUserProvider.future);
  return ref
      .read(internshipRepositoryProvider)
      .recommendedFor(user?.skills ?? const []);
});

class StudentDashboard extends ConsumerWidget {
  const StudentDashboard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentAppUserProvider);
    final recommended = ref.watch(recommendedProvider);
    final apps = me.value == null
        ? null
        : ref.watch(applicationsStreamProvider(me.value!.uid));

    return Scaffold(
      key: const Key('student_dashboard'),
      appBar: AppBar(
        title: Text('Hi, ${me.value?.fullName.split(' ').first ?? ''}'),
        actions: [
          IconButton(
            key: const Key('notifications_button'),
            onPressed: () => context.push('/notifications'),
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
          ),
          IconButton(
            key: const Key('chats_button'),
            onPressed: () => context.push('/chats'),
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: 'Chats',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(recommendedProvider),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          _Stats(apps: apps?.value ?? const []),
          const SizedBox(height: 16),
          Text('Recommended for you',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          recommended.when(
            data: (list) => list.isEmpty
                ? const EmptyState(
                    icon: Icons.work_outline,
                    title: 'No matches yet',
                    subtitle:
                        'Add more skills to your profile to see recommendations.')
                : Column(children: [
                    for (final i in list)
                      Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InternshipCard(
                              internship: i,
                              onTap: () =>
                                  context.push('/internship/${i.id}'))),
                  ]),
            error: (e, _) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(Icons.error_outline,
                        color: Theme.of(context).colorScheme.error, size: 32),
                    const SizedBox(height: 12),
                    Text('Unable to load recommendations',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                                color: Theme.of(context).colorScheme.error)),
                    const SizedBox(height: 8),
                    Text('Please try again or check your internet connection.',
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(recommendedProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
            loading: () => Column(
                children: List.generate(
                    3,
                    (_) => const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: LoadingSkeleton(height: 120)))),
          ),
        ]),
      ),
    );
  }
}

final applicationsStreamProvider = StreamProvider.family.autoDispose(
    (ref, String uid) =>
        ref.read(applicationRepositoryProvider).watchByStudent(uid));

class _Stats extends StatelessWidget {
  final List<Application> apps;
  const _Stats({required this.apps});
  @override
  Widget build(BuildContext context) {
    int by(String s) => apps.where((a) => a.status.value == s).length;
    return Row(children: [
      _StatCard(label: 'Applied', value: by('applied')),
      const SizedBox(width: 8),
      _StatCard(label: 'Interview', value: by('interview')),
      const SizedBox(width: 8),
      _StatCard(label: 'Accepted', value: by('accepted')),
    ]);
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  const _StatCard({required this.label, required this.value});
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
