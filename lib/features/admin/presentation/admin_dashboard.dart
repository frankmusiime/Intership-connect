import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../features/auth/auth_controller.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/startup_repository.dart';
import '../../../models/verification_request.dart';
import '../../../models/user_role.dart';

final pendingVerificationsProvider =
    StreamProvider.autoDispose<List<VerificationRequest>>((ref) async* {
  final user = await ref.watch(currentAppUserProvider.future);
  if (user == null || user.role != UserRole.admin) {
    yield <VerificationRequest>[];
    return;
  }
  yield* ref.read(startupRepositoryProvider).watchPendingRequests();
});

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reqs = ref.watch(pendingVerificationsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Admin'), actions: [
        IconButton(
            tooltip: 'Startups',
            onPressed: () => context.push('/admin/startups'),
            icon: const Icon(Icons.apartment_outlined)),
        IconButton(
          onPressed: () async {
            await ref.read(authControllerProvider.notifier).signOut();
            ref.invalidate(authControllerProvider);
          },
          icon: const Icon(Icons.logout),
        ),
      ]),
      body: reqs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? const Center(child: Text('No pending verifications'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final r = list[i];
                  return Card(
                      child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.startupName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                const SizedBox(height: 4),
                                Text(r.aluEmail,
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                                const SizedBox(height: 8),
                                Text(r.businessDescription),
                                const SizedBox(height: 12),
                                Row(children: [
                                  Expanded(
                                      child: OutlinedButton(
                                          onPressed: () => ref
                                              .read(startupRepositoryProvider)
                                              .reviewVerification(
                                                  requestId: r.id,
                                                  startupId: r.startupId,
                                                  approve: false,
                                                  note: 'Not enough evidence'),
                                          child: const Text('Reject'))),
                                  const SizedBox(width: 8),
                                  Expanded(
                                      child: FilledButton(
                                          onPressed: () => ref
                                              .read(startupRepositoryProvider)
                                              .reviewVerification(
                                                  requestId: r.id,
                                                  startupId: r.startupId,
                                                  approve: true),
                                          child: const Text('Approve'))),
                                ]),
                              ])));
                }),
      ),
    );
  }
}
