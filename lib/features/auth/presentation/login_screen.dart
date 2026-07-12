import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/validators.dart';
import '../auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    await ref.read(authControllerProvider.notifier).signIn(_email.text.trim(), _password.text);
    final st = ref.read(authControllerProvider);
    if (st.hasError && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${st.error}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider).isLoading;
    final t = Theme.of(context);
    return Scaffold(
      key: const Key('login_screen'),
      body: SafeArea(child: Center(
        child: SingleChildScrollView(padding: const EdgeInsets.all(24),
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420),
            child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Icon(Icons.handshake_rounded, size: 56, color: t.colorScheme.primary),
              const SizedBox(height: 16),
              Text('Welcome back', style: t.textTheme.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text('Log in to ALU Internship Connect',
                style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.outline),
                textAlign: TextAlign.center),
              const SizedBox(height: 28),
              TextFormField(controller: _email, validator: Validators.email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 12),
              TextFormField(controller: _password, obscureText: _obscure,
                validator: Validators.password,
                decoration: InputDecoration(labelText: 'Password',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility)))),
              Align(alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => context.push('/forgot'),
                  child: const Text('Forgot password?'))),
              const SizedBox(height: 8),
              FilledButton(onPressed: loading ? null : _submit,
                child: loading ? const CircularProgressIndicator() : const Text('Log in')),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: loading ? null : () =>
                  ref.read(authControllerProvider.notifier).signInGoogle(),
                icon: const Icon(Icons.g_mobiledata, size: 28),
                label: const Text('Continue with Google'),
              ),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text("Don't have an account? "),
                TextButton(onPressed: () => context.push('/role'),
                  child: const Text('Sign up')),
              ]),
            ])))),
      )),
    );
  }
}
