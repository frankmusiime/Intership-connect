import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../models/internship.dart';
import '../../../models/application.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/internship_repository.dart';
import '../../../repositories/application_repository.dart';

final internshipProvider = FutureProvider.family.autoDispose(
    (ref, String id) => ref.read(internshipRepositoryProvider).get(id));

final studentApplicationProvider = FutureProvider.autoDispose
    .family<Application?, ({String studentId, String internshipId})>(
        (ref, args) {
  return ref
      .read(applicationRepositoryProvider)
      .getByStudentAndInternship(args.studentId, args.internshipId);
});

class InternshipDetailScreen extends ConsumerWidget {
  final String id;
  const InternshipDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(internshipProvider(id));
    return Scaffold(
      key: const Key('internship_detail_screen'),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (i) => i == null
            ? const Center(child: Text('Not found'))
            : _Body(internship: i),
      ),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  final Internship internship;
  const _Body({required this.internship});

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _submitting = false;
  bool _appliedLocally = false;

  Future<void> _apply(BuildContext context) async {
    final user = ref.read(currentAppUserProvider).value;
    if (user == null) return;
    setState(() => _submitting = true);

    final letter = await showDialog<String>(
        context: context, builder: (_) => const _CoverLetterDialog());
    if (letter == null) {
      if (mounted) setState(() => _submitting = false);
      return;
    }

    try {
      await ref.read(applicationRepositoryProvider).apply(Application(
            id: '',
            internshipId: widget.internship.id,
            internshipTitle: widget.internship.title,
            startupId: widget.internship.startupId,
            founderId: widget.internship.founderId,
            studentId: user.uid,
            studentName: user.fullName,
            studentPhotoUrl: user.photoUrl,
            cvUrl: user.cvUrl,
            coverLetter: letter,
            portfolioUrl: user.portfolioUrl,
            createdAt: DateTime.now(),
          ));
      if (mounted) {
        setState(() => _appliedLocally = true);
      }
      ref.invalidate(studentApplicationProvider(
        (studentId: user.uid, internshipId: widget.internship.id),
      ));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application submitted.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit application: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final user = ref.watch(currentAppUserProvider).value;
    final isFounder = user != null && user.uid == widget.internship.founderId;
    final applicationAsync = user == null
        ? const AsyncValue<Application?>.data(null)
        : ref.watch(studentApplicationProvider(
            (studentId: user.uid, internshipId: widget.internship.id),
          ));
    final alreadyApplied =
        _appliedLocally || applicationAsync.valueOrNull != null;
    final buttonLabel = _submitting
        ? 'Submitting...'
        : applicationAsync.isLoading
            ? 'Checking...'
            : alreadyApplied
                ? 'Applied'
                : 'Apply Now';
    final showApplyButton = !isFounder && user != null;
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 240,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    t.colorScheme.primary.withValues(alpha: 0.1),
                    t.colorScheme.secondaryContainer.withValues(alpha: 0.3),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.internship.startupLogoUrl != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: CachedNetworkImage(
                          imageUrl: widget.internship.startupLogoUrl!,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: t.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.business, size: 32),
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Text(
                      widget.internship.title,
                      style: t.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.business_center,
                            size: 16, color: t.colorScheme.outline),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.internship.startupName,
                            style: t.textTheme.titleMedium?.copyWith(
                              color: t.colorScheme.outline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _chip(t, widget.internship.workMode.name),
                        _chip(t, widget.internship.isPaid ? 'Paid' : 'Unpaid'),
                        if (widget.internship.location != null)
                          _chip(t, widget.internship.location!),
                        _chip(t, widget.internship.category),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'About',
                        style: t.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.internship.description,
                        style: t.textTheme.bodyMedium?.copyWith(height: 1.5),
                      ),
                    ],
                  ),
                ),
                if (widget.internship.responsibilities.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _InfoCard(
                    child: _Section(
                      title: 'Responsibilities',
                      items: widget.internship.responsibilities,
                    ),
                  ),
                ],
                if (widget.internship.requirements.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _InfoCard(
                    child: _Section(
                      title: 'Requirements',
                      items: widget.internship.requirements,
                    ),
                  ),
                ],
                if (widget.internship.requiredSkills.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _InfoCard(
                    child: _Section(
                      title: 'Required Skills',
                      chips: widget.internship.requiredSkills,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _InfoCard(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:
                          t.colorScheme.errorContainer.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: t.colorScheme.error.withValues(alpha: 0.18)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today,
                            size: 20, color: t.colorScheme.error),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Application Deadline',
                                style: t.textTheme.labelSmall
                                    ?.copyWith(color: t.colorScheme.error),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat.yMMMd()
                                    .format(widget.internship.deadline),
                                style: t.textTheme.titleMedium?.copyWith(
                                  color: t.colorScheme.error,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (showApplyButton)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _submitting ||
                              alreadyApplied ||
                              applicationAsync.isLoading
                          ? null
                          : () => _apply(context),
                      icon: const Icon(Icons.send),
                      label: Text(buttonLabel),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip(ThemeData t, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: t.colorScheme.secondaryContainer.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(8),
          border:
              Border.all(color: t.colorScheme.outline.withValues(alpha: 0.2)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: t.colorScheme.onSecondaryContainer,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
      );
}

class _InfoCard extends StatelessWidget {
  final Widget child;

  const _InfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: child,
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<String>? items;
  final List<String>? chips;
  const _Section({required this.title, this.items, this.chips});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        title,
        style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 12),
      if (items != null)
        ...items!.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: t.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(item, style: t.textTheme.bodyMedium)),
                ],
              ),
            )),
      if (chips != null)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: chips!
              .map((chip) => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color:
                          t.colorScheme.primaryContainer.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: t.colorScheme.primary.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      chip,
                      style: TextStyle(
                        color: t.colorScheme.onPrimaryContainer,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ))
              .toList(),
        ),
    ]);
  }
}

class _CoverLetterDialog extends StatefulWidget {
  const _CoverLetterDialog();
  @override
  State<_CoverLetterDialog> createState() => _CLDS();
}

class _CLDS extends State<_CoverLetterDialog> {
  final _c = TextEditingController();
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Cover letter'),
        content: TextField(
            controller: _c,
            maxLines: 6,
            decoration: const InputDecoration(
                hintText: 'Tell the founder why you are a great fit...')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, _c.text),
              child: const Text('Submit')),
        ],
      );
}
