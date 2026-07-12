import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/user_role.dart';
import '../../../models/startup.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/startup_repository.dart';

final allStartupsProvider =
    StreamProvider.autoDispose<List<Startup>>((ref) async* {
  final user = await ref.watch(currentAppUserProvider.future);
  if (user == null || user.role != UserRole.admin) {
    yield <Startup>[];
    return;
  }
  yield* ref.read(startupRepositoryProvider).watchAllStartups();
});

class AdminStartupsScreen extends ConsumerWidget {
  const AdminStartupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startups = ref.watch(allStartupsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Startups')),
      body: startups.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('No startups found'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, index) {
              final startup = list[index];
              return Card(
                child: ListTile(
                  title: Text(startup.name),
                  subtitle: Text(
                    '${startup.industry} · ${startup.status.name}${startup.rejectionReason == null ? '' : ' · ${startup.rejectionReason}'}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'approve') {
                        await ref.read(startupRepositoryProvider).setStatus(
                              startup.id,
                              StartupStatus.approved,
                            );
                      } else if (value == 'reject') {
                        await ref.read(startupRepositoryProvider).setStatus(
                              startup.id,
                              StartupStatus.rejected,
                              reason: 'Rejected by admin',
                            );
                      } else if (value == 'suspend') {
                        await ref.read(startupRepositoryProvider).setStatus(
                              startup.id,
                              StartupStatus.suspended,
                              reason: 'Suspended by admin',
                            );
                      }
                    },
                    itemBuilder: (_) => [
                      if (startup.status != StartupStatus.approved)
                        const PopupMenuItem(
                            value: 'approve', child: Text('Approve')),
                      if (startup.status != StartupStatus.rejected)
                        const PopupMenuItem(
                            value: 'reject', child: Text('Reject')),
                      if (startup.status != StartupStatus.suspended)
                        const PopupMenuItem(
                            value: 'suspend', child: Text('Suspend')),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
