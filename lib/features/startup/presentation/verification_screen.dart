import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/validators.dart';
import '../../../models/verification_request.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/startup_repository.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  final String startupId;
  const VerificationScreen({super.key, required this.startupId});
  @override
  ConsumerState<VerificationScreen> createState() => _S();
}

class _S extends ConsumerState<VerificationScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _desc = TextEditingController();
  bool _saving = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final user = ref.read(currentAppUserProvider).value!;
    setState(() => _saving = true);
    try {
      await ref.read(startupRepositoryProvider).submitVerification(VerificationRequest(
        id: '', founderId: user.uid, startupId: widget.startupId,
        startupName: _name.text.trim(), aluEmail: _email.text.trim(),
        businessDescription: _desc.text.trim(),
        createdAt: DateTime.now(),
      ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification submitted. You will be notified.')));
        context.go('/startup');
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Submit verification')),
    body: SingleChildScrollView(padding: const EdgeInsets.all(16),
      child: Form(key: _form, child: Column(children: [
        TextFormField(controller: _name,
          validator: (v) => Validators.required(v, 'Startup name'),
          decoration: const InputDecoration(labelText: 'Legal / brand name')),
        const SizedBox(height: 12),
        TextFormField(controller: _email, validator: Validators.email,
          decoration: const InputDecoration(labelText: 'Founder ALU email')),
        const SizedBox(height: 12),
        TextFormField(controller: _desc, maxLines: 5,
          validator: (v) => Validators.required(v, 'Description'),
          decoration: const InputDecoration(labelText: 'Business description / evidence')),
        const SizedBox(height: 24),
        SizedBox(width: double.infinity,
          child: FilledButton(onPressed: _saving ? null : _submit,
            child: _saving ? const CircularProgressIndicator() : const Text('Submit'))),
      ]))),
  );
}
