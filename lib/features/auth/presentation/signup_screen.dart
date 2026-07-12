import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/validators.dart';
import '../../../models/user_role.dart';
import '../auth_controller.dart';

class SignupScreen extends ConsumerStatefulWidget {
  final UserRole role;
  const SignupScreen({super.key, required this.role});
  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await ref.read(authControllerProvider.notifier).signUp(
          email: _email.text.trim(),
          password: _password.text,
          fullName: _name.text.trim(),
          role: widget.role,
        );
    if (!mounted) return;
    final st = ref.read(authControllerProvider);
    if (st.hasError) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${st.error}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider).isLoading;
    final requiresAluEmail = widget.role == UserRole.student;

    return Scaffold(
      key: const Key('signup_screen'),
      appBar: AppBar(title: Text('Create ${widget.role.name} account')),
      body: SafeArea(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                  key: _form,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                            controller: _name,
                            validator: (v) =>
                                Validators.required(v, 'Full name'),
                            decoration: const InputDecoration(
                              labelText: 'Full name',
                              prefixIcon: Icon(Icons.person),
                            )),
                        const SizedBox(height: 16),
                        TextFormField(
                            controller: _email,
                            validator: requiresAluEmail
                                ? Validators.aluEmail
                                : Validators.email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              prefixIcon: const Icon(Icons.email),
                              helperText: requiresAluEmail
                                  ? 'Must use your ALU student email'
                                  : null,
                            )),
                        const SizedBox(height: 16),
                        TextFormField(
                            controller: _password,
                            obscureText: _obscure,
                            validator: Validators.password,
                            decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock),
                                suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(_obscure
                                        ? Icons.visibility_off
                                        : Icons.visibility)))),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: loading ? null : _submit,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: loading
                              ? const CircularProgressIndicator()
                              : const Text('Create account',
                                  style: TextStyle(fontSize: 16)),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                            onPressed: () => context.go('/role'),
                            child:
                                const Text('Already have an account? Log in')),
                      ])))),
    );
  }
}
