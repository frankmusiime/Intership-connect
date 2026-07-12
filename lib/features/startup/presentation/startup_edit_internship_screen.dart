import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/validators.dart';
import '../../../models/internship.dart';
import '../../../repositories/internship_repository.dart';

final editInternshipProvider =
    FutureProvider.autoDispose.family<Internship?, String>(
  (ref, id) => ref.read(internshipRepositoryProvider).get(id),
);

class StartupEditInternshipScreen extends ConsumerStatefulWidget {
  final String internshipId;
  const StartupEditInternshipScreen({super.key, required this.internshipId});

  @override
  ConsumerState<StartupEditInternshipScreen> createState() => _S();
}

class _S extends ConsumerState<StartupEditInternshipScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _responsibilities = TextEditingController();
  final _requirements = TextEditingController();
  final _skills = TextEditingController();
  final _category = TextEditingController();
  final _location = TextEditingController();
  final _duration = TextEditingController();
  WorkMode _mode = WorkMode.remote;
  bool _paid = true;
  DateTime _deadline = DateTime.now().add(const Duration(days: 30));
  bool _saving = false;
  bool _loaded = false;

  void _load(Internship i) {
    if (_loaded) return;
    _loaded = true;
    _title.text = i.title;
    _desc.text = i.description;
    _responsibilities.text = i.responsibilities.join('\n');
    _requirements.text = i.requirements.join('\n');
    _skills.text = i.requiredSkills.join(', ');
    _category.text = i.category;
    _location.text = i.location ?? '';
    _duration.text = i.duration;
    _mode = i.workMode;
    _paid = i.isPaid;
    _deadline = i.deadline;
  }

  Future<void> _save(Internship current) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(internshipRepositoryProvider).update(Internship(
            id: current.id,
            startupId: current.startupId,
            startupName: current.startupName,
            startupLogoUrl: current.startupLogoUrl,
            founderId: current.founderId,
            title: _title.text.trim(),
            description: _desc.text.trim(),
            responsibilities: _responsibilities.text
                .split('\n')
                .where((e) => e.trim().isNotEmpty)
                .toList(),
            requirements: _requirements.text
                .split('\n')
                .where((e) => e.trim().isNotEmpty)
                .toList(),
            requiredSkills: _skills.text
                .split(',')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toList(),
            category: _category.text.trim(),
            location:
                _location.text.trim().isEmpty ? null : _location.text.trim(),
            workMode: _mode,
            isPaid: _paid,
            duration: _duration.text.trim(),
            deadline: _deadline,
            createdAt: current.createdAt,
            status: current.status,
            applicationCount: current.applicationCount,
          ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Internship updated.')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _responsibilities.dispose();
    _requirements.dispose();
    _skills.dispose();
    _category.dispose();
    _location.dispose();
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(editInternshipProvider(widget.internshipId));

    return Scaffold(
      appBar: AppBar(title: const Text('Edit internship')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (internship) {
          if (internship == null) {
            return const Center(child: Text('Not found'));
          }
          _load(internship);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _form,
              child: Column(
                children: [
                  TextFormField(
                    controller: _title,
                    validator: (v) => Validators.required(v, 'Title'),
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _desc,
                    maxLines: 4,
                    validator: (v) => Validators.required(v, 'Description'),
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _responsibilities,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        labelText: 'Responsibilities (one per line)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _requirements,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        labelText: 'Requirements (one per line)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _skills,
                    decoration: const InputDecoration(
                        labelText: 'Skills (comma separated)'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _category,
                          decoration:
                              const InputDecoration(labelText: 'Category'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _duration,
                          decoration:
                              const InputDecoration(labelText: 'Duration'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _location,
                    decoration: const InputDecoration(labelText: 'Location'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<WorkMode>(
                    initialValue: _mode,
                    items: WorkMode.values
                        .map((w) =>
                            DropdownMenuItem(value: w, child: Text(w.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _mode = v!),
                    decoration: const InputDecoration(labelText: 'Work mode'),
                  ),
                  SwitchListTile(
                    value: _paid,
                    onChanged: (v) => setState(() => _paid = v),
                    title: const Text('Paid internship'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Application deadline'),
                    subtitle:
                        Text(_deadline.toLocal().toString().split(' ').first),
                    trailing: IconButton(
                      icon: const Icon(Icons.calendar_month),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: context,
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)),
                          initialDate: _deadline,
                        );
                        if (d != null) setState(() => _deadline = d);
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : () => _save(internship),
                      child: _saving
                          ? const CircularProgressIndicator()
                          : const Text('Save changes'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
