import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/validators.dart';
import '../../../models/startup.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/startup_repository.dart';

class StartupRegisterScreen extends ConsumerStatefulWidget {
  const StartupRegisterScreen({super.key});
  @override
  ConsumerState<StartupRegisterScreen> createState() => _S();
}

class _S extends ConsumerState<StartupRegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _industry = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _website = TextEditingController();
  bool _saving = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final user = ref.read(currentAppUserProvider).value!;
    setState(() => _saving = true);
    try {
      final s = await ref.read(startupRepositoryProvider).create(Startup(
        id: '', founderId: user.uid, name: _name.text.trim(),
        description: _description.text.trim(),
        industry: _industry.text.trim().isEmpty ? 'Other' : _industry.text.trim(),
        location: _location.text.trim().isEmpty ? null : _location.text.trim(),
        website: _website.text.trim().isEmpty ? null : _website.text.trim(),
        createdAt: DateTime.now(),
      ));
      if (mounted) context.go('/startup/verify/${s.id}');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Register startup')),
    body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(16),
      child: Form(key: _form, child: Column(children: [
        TextFormField(controller: _name, validator: (v) => Validators.required(v, 'Name'),
          decoration: const InputDecoration(labelText: 'Startup name')),
        const SizedBox(height: 12),
        TextFormField(controller: _industry,
          decoration: const InputDecoration(labelText: 'Industry')),
        const SizedBox(height: 12),
        TextFormField(controller: _description, maxLines: 4,
          validator: (v) => Validators.required(v, 'Description'),
          decoration: const InputDecoration(labelText: 'Description')),
        const SizedBox(height: 12),
        TextFormField(controller: _location,
          decoration: const InputDecoration(labelText: 'Location')),
        const SizedBox(height: 12),
        TextFormField(controller: _website, validator: Validators.url,
          decoration: const InputDecoration(labelText: 'Website (optional)')),
        const SizedBox(height: 24),
        SizedBox(width: double.infinity,
          child: FilledButton(onPressed: _saving ? null : _submit,
            child: _saving ? const CircularProgressIndicator() : const Text('Continue to verification'))),
      ])))),
  );
}
