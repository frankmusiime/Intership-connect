import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/application.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/application_repository.dart';
import '../../../shared/widgets/empty_state.dart';

final studentApplicationsProvider =
    StreamProvider.autoDispose<List<Application>>((ref) async* {
  final user = await ref.watch(currentAppUserProvider.future);
  if (user == null) {
    yield <Application>[];
    return;
  }
  yield* ref.read(applicationRepositoryProvider).watchByStudent(user.uid);
});

class ApplicationsScreen extends ConsumerWidget {
  const ApplicationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentAppUserProvider).value;
    if (user == null) return const SizedBox.shrink();
    final stream = ref.watch(studentApplicationsProvider);
    return Scaffold(
      key: const Key('applications_screen'),
      appBar: AppBar(title: const Text('My applications')),
      body: stream.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => list.isEmpty
            ? const EmptyState(
                icon: Icons.inbox_outlined, title: 'No applications yet')
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final a = list[i];
                  return Card(
                      child: ListTile(
                    title: Text(a.internshipTitle),
                    subtitle: Text('Status: ${a.status.label}'),
                    trailing: _StatusBadge(status: a.status),
                  ));
                }),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ApplicationStatus status;
  const _StatusBadge({required this.status});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = switch (status) {
      ApplicationStatus.accepted => cs.primary,
      ApplicationStatus.rejected => cs.error,
      ApplicationStatus.interview => cs.tertiary,
      _ => cs.outline,
    };
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20)),
        child:
            Text(status.label, style: TextStyle(color: color, fontSize: 12)));
  }
}
