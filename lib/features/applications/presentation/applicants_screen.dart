import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/application.dart';
import '../../../repositories/application_repository.dart';
import '../../../shared/widgets/empty_state.dart';

final applicantsProvider = StreamProvider.family.autoDispose<List<Application>, String>(
  (ref, internshipId) {
    return ref.read(applicationRepositoryProvider).watchByInternship(internshipId);
  },
);

class ApplicantsScreen extends ConsumerWidget {
  final String? internshipId;
  const ApplicantsScreen({super.key, this.internshipId});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(applicationRepositoryProvider);
    
    if (internshipId == null || internshipId!.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Applicants')),
        body: const Center(
          child: Text('No internship specified'),
        ),
      );
    }
    
    final applicants = ref.watch(applicantsProvider(internshipId!));
    
    return Scaffold(
      appBar: AppBar(title: const Text('Applicants')),
      body: applicants.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) => list.isEmpty
          ? const EmptyState(icon: Icons.people_outline, title: 'No applicants yet')
          : ListView.separated(padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final a = list[i];
              return Card(child: Padding(padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    CircleAvatar(child: Text(a.studentName.isEmpty ? '?' : a.studentName[0])),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.studentName, style: Theme.of(context).textTheme.titleSmall),
                        Text(a.status.label, style: Theme.of(context).textTheme.bodySmall),
                      ])),
                  ]),
                  if (a.coverLetter != null && a.coverLetter!.isNotEmpty) Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(a.coverLetter!, maxLines: 3, overflow: TextOverflow.ellipsis)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, children: [
                    _StatusActionButton(
                      label: 'Reviewed',
                      targetStatus: ApplicationStatus.reviewed,
                      currentStatus: a.status,
                      onPressed: () =>
                          repo.updateStatus(a.id, ApplicationStatus.reviewed),
                    ),
                    _StatusActionButton(
                      label: 'Interview',
                      targetStatus: ApplicationStatus.interview,
                      currentStatus: a.status,
                      onPressed: () =>
                          repo.updateStatus(a.id, ApplicationStatus.interview),
                    ),
                    _StatusActionButton(
                      label: 'Accept',
                      targetStatus: ApplicationStatus.accepted,
                      currentStatus: a.status,
                      onPressed: () =>
                          repo.updateStatus(a.id, ApplicationStatus.accepted),
                    ),
                    _StatusActionButton(
                      label: 'Reject',
                      targetStatus: ApplicationStatus.rejected,
                      currentStatus: a.status,
                      onPressed: () =>
                          repo.updateStatus(a.id, ApplicationStatus.rejected),
                    ),
                  ]),
                ])));
            }),
      ),
    );
  }
}

class _StatusActionButton extends StatelessWidget {
  const _StatusActionButton({
    required this.label,
    required this.targetStatus,
    required this.currentStatus,
    required this.onPressed,
  });

  final String label;
  final ApplicationStatus targetStatus;
  final ApplicationStatus currentStatus;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isSelected = currentStatus == targetStatus;
    if (isSelected) {
      return FilledButton(onPressed: onPressed, child: Text(label));
    }
    return OutlinedButton(onPressed: onPressed, child: Text(label));
  }
}
