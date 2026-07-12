import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/validators.dart';
import '../../../models/internship.dart';
import '../../../models/startup.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/internship_repository.dart';
import '../../../repositories/startup_repository.dart';

final founderApprovedStartupsProvider =
    StreamProvider.autoDispose<List<Startup>>((ref) async* {
  final user = await ref.watch(currentAppUserProvider.future);
  if (user == null) {
    yield <Startup>[];
    return;
  }
  yield* ref.read(startupRepositoryProvider).watchByFounder(user.uid);
});

class PostInternshipScreen extends ConsumerStatefulWidget {
  const PostInternshipScreen({super.key});
  @override
  ConsumerState<PostInternshipScreen> createState() => _S();
}

class _S extends ConsumerState<PostInternshipScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _responsibilities = TextEditingController();
  final _requirements = TextEditingController();
  final _skills = TextEditingController();
  final _category = TextEditingController(text: 'Engineering');
  final _location = TextEditingController();
  final _duration = TextEditingController(text: '3 months');
  WorkMode _mode = WorkMode.remote;
  bool _paid = true;
  DateTime _deadline = DateTime.now().add(const Duration(days: 30));
  bool _saving = false;
  Startup? _selectedStartup;

  Future<void> _submit(Startup startup) async {
    if (!_form.currentState!.validate()) return;
    final user = ref.read(currentAppUserProvider).value!;
    setState(() => _saving = true);
    try {
      await ref.read(internshipRepositoryProvider).create(Internship(
            id: '',
            startupId: startup.id,
            startupName: startup.name,
            startupLogoUrl: startup.logoUrl,
            founderId: user.uid,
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
            createdAt: DateTime.now(),
          ));
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Internship posted.')));
        context.go('/startup');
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
  Widget build(BuildContext context) {
    final user = ref.watch(currentAppUserProvider).value;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final startups = ref.watch(founderApprovedStartupsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Post internship')),
      body: startups.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          final approvedStartups =
              list.where((s) => s.status == StartupStatus.approved).toList();
          if (approvedStartups.isEmpty) {
            return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                    child: Text(
                        'Your startup must be verified before posting internships.')));
          }
          if (_selectedStartup == null ||
              !approvedStartups.any((s) => s.id == _selectedStartup?.id)) {
            _selectedStartup = approvedStartups.first;
          }
          final startup = _selectedStartup!;
          return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                  key: _form,
                  child: Column(children: [
                    if (approvedStartups.length > 1)
                      DropdownButtonFormField<Startup>(
                        initialValue: startup,
                        items: approvedStartups
                            .map((s) =>
                                DropdownMenuItem(value: s, child: Text(s.name)))
                            .toList(),
                        onChanged: (s) => setState(() => _selectedStartup = s),
                        decoration:
                            const InputDecoration(labelText: 'Select startup'),
                      ),
                    if (approvedStartups.length > 1) const SizedBox(height: 12),
                    TextFormField(
                        controller: _title,
                        validator: (v) => Validators.required(v, 'Title'),
                        decoration: const InputDecoration(labelText: 'Title')),
                    const SizedBox(height: 12),
                    TextFormField(
                        controller: _desc,
                        maxLines: 4,
                        validator: (v) => Validators.required(v, 'Description'),
                        decoration:
                            const InputDecoration(labelText: 'Description')),
                    const SizedBox(height: 12),
                    TextFormField(
                        controller: _responsibilities,
                        maxLines: 3,
                        decoration: const InputDecoration(
                            labelText: 'Responsibilities (one per line)')),
                    const SizedBox(height: 12),
                    TextFormField(
                        controller: _requirements,
                        maxLines: 3,
                        decoration: const InputDecoration(
                            labelText: 'Requirements (one per line)')),
                    const SizedBox(height: 12),
                    TextFormField(
                        controller: _skills,
                        decoration: const InputDecoration(
                            labelText: 'Skills (comma separated)')),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                          child: TextFormField(
                              controller: _category,
                              decoration: const InputDecoration(
                                  labelText: 'Category'))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: TextFormField(
                              controller: _duration,
                              decoration: const InputDecoration(
                                  labelText: 'Duration'))),
                    ]),
                    const SizedBox(height: 12),
                    TextFormField(
                        controller: _location,
                        decoration:
                            const InputDecoration(labelText: 'Location')),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<WorkMode>(
                        initialValue: _mode,
                        items: WorkMode.values
                            .map((w) =>
                                DropdownMenuItem(value: w, child: Text(w.name)))
                            .toList(),
                        onChanged: (v) => setState(() => _mode = v!),
                        decoration:
                            const InputDecoration(labelText: 'Work mode')),
                    SwitchListTile(
                        value: _paid,
                        onChanged: (v) => setState(() => _paid = v),
                        title: const Text('Paid internship')),
                    ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Application deadline'),
                        subtitle:
                            Text('${_deadline.toLocal()}'.split(' ').first),
                        trailing: IconButton(
                            icon: const Icon(Icons.calendar_month),
                            onPressed: () async {
                              final d = await showDatePicker(
                                  context: context,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now()
                                      .add(const Duration(days: 365)),
                                  initialDate: _deadline);
                              if (d != null) setState(() => _deadline = d);
                            })),
                    const SizedBox(height: 16),
                    SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                            onPressed: _saving ? null : () => _submit(startup),
                            child: _saving
                                ? const CircularProgressIndicator()
                                : const Text('Publish'))),
                  ])));
        },
      ),
    );
  }
}
