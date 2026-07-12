import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/internship.dart';
import '../../../models/startup.dart';
import '../../../repositories/application_repository.dart';
import '../../../models/application.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/internship_repository.dart';
import '../../../repositories/startup_repository.dart';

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

class StartupInternshipsScreen extends ConsumerWidget {
  const StartupInternshipsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startups = ref.watch(founderStartupsProvider);
    final internships = ref.watch(founderInternshipsProvider);
    final applications = ref.watch(founderApplicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage internships'),
        actions: [
          IconButton(
            tooltip: 'Create post',
            onPressed: () => context.push('/startup/post'),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: startups.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (startupsList) {
          if (startupsList.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Register a startup first to manage internships.'),
              ),
            );
          }

          return internships.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (allInternships) {
              final mine = allInternships
                  .where((i) => startupsList.any((s) => s.id == i.startupId))
                  .toList();

              if (mine.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No internships yet.'),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () => context.push('/startup/post'),
                          child: const Text('Post internship'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: mine.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, index) {
                  final item = mine[index];
                  final applicantCount = applications.value
                          ?.where((a) => a.internshipId == item.id)
                          .length ??
                      0;
                  return Card(
                    child: ListTile(
                      title: Text(item.title),
                      subtitle: Text(
                        '${item.startupName} · ${item.status.name} · $applicantCount applicants',
                      ),
                      isThreeLine: true,
                      onTap: () => context.push('/internship/${item.id}'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'view') {
                            if (context.mounted) {
                              context.push('/internship/${item.id}');
                            }
                          } else if (value == 'edit') {
                            if (context.mounted) {
                              context
                                  .push('/startup/internships/${item.id}/edit');
                            }
                          } else if (value == 'applicants') {
                            if (context.mounted) {
                              context.push('/startup/applicants?id=${item.id}');
                            }
                          } else if (value == 'open') {
                            await ref
                                .read(internshipRepositoryProvider)
                                .setStatus(
                                  item.id,
                                  InternshipStatus.active,
                                );
                          } else if (value == 'close') {
                            await ref
                                .read(internshipRepositoryProvider)
                                .setStatus(
                                  item.id,
                                  InternshipStatus.closed,
                                );
                          } else if (value == 'delete') {
                            await ref
                                .read(internshipRepositoryProvider)
                                .delete(item.id);
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                              value: 'view', child: Text('View details')),
                          const PopupMenuItem(
                              value: 'edit', child: Text('Edit')),
                          const PopupMenuItem(
                              value: 'applicants', child: Text('Applicants')),
                          if (item.status != InternshipStatus.active)
                            const PopupMenuItem(
                                value: 'open', child: Text('Open')),
                          if (item.status == InternshipStatus.active)
                            const PopupMenuItem(
                                value: 'close', child: Text('Close')),
                          const PopupMenuItem(
                              value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
