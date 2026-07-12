import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../models/user_role.dart';
import '../../../core/utils/validators.dart';
import '../../auth/auth_controller.dart';

class RoleSelectScreen extends ConsumerStatefulWidget {
  const RoleSelectScreen({super.key});
  @override
  ConsumerState<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends ConsumerState<RoleSelectScreen> {
  UserRole? _selectedRole;
  bool _isLoginMode = false;
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(authControllerProvider.notifier).signIn(
          _emailController.text.trim(),
          _passwordController.text,
        );

    final state = ref.read(authControllerProvider);
    if (state.hasError && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${state.error}')),
      );
    }
  }

  void _handleRoleSelection(UserRole role) {
    setState(() {
      _selectedRole = role;
      _isLoginMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider).isLoading;
    final t = Theme.of(context);

    return Scaffold(
      key: const Key('role_select_screen'),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),
                    Icon(
                      Icons.handshake_rounded,
                      size: 80,
                      color: t.colorScheme.primary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'ALU Internship Connect',
                      style: t.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: t.colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Connecting ALU students with student-led startups',
                      style: t.textTheme.bodyLarge?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),

                    // Mode Toggle
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('Sign Up'),
                          icon: Icon(Icons.person_add),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('Log In'),
                          icon: Icon(Icons.login),
                        ),
                      ],
                      selected: {_isLoginMode},
                      onSelectionChanged: (Set<bool> selected) {
                        setState(() {
                          _isLoginMode = selected.first;
                          _selectedRole = null;
                        });
                      },
                    ),
                    const SizedBox(height: 32),

                    if (_isLoginMode) ...[
                      // Login Form
                      TextFormField(
                        controller: _emailController,
                        validator: Validators.email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        validator: Validators.password,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                            icon: Icon(_obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => context.push('/forgot'),
                          child: const Text('Forgot password?'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: loading ? null : _handleLogin,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: loading
                            ? const CircularProgressIndicator()
                            : const Text('Log In',
                                style: TextStyle(fontSize: 16)),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: loading
                            ? null
                            : () => ref
                                .read(authControllerProvider.notifier)
                                .signInGoogle(),
                        icon: const Icon(Icons.g_mobiledata, size: 24),
                        label: const Text('Continue with Google'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ] else ...[
                      // Role Selection for Signup
                      Text(
                        'I am a...',
                        style: t.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: t.colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      _RoleCard(
                        icon: Icons.school_rounded,
                        title: 'Student',
                        subtitle: 'Find and apply to internships',
                        color: t.colorScheme.primary,
                        selected: _selectedRole == UserRole.student,
                        onTap: () => _handleRoleSelection(UserRole.student),
                      ),
                      const SizedBox(height: 16),
                      _RoleCard(
                        icon: Icons.rocket_launch_rounded,
                        title: 'Startup Founder',
                        subtitle: 'Post internships and hire ALU students',
                        color: t.colorScheme.secondary,
                        selected: _selectedRole == UserRole.founder,
                        onTap: () => _handleRoleSelection(UserRole.founder),
                      ),
                      const SizedBox(height: 16),
                      _RoleCard(
                        icon: Icons.admin_panel_settings_rounded,
                        title: 'Admin',
                        subtitle: 'For platform administrators',
                        color: t.colorScheme.tertiary,
                        selected: _selectedRole == UserRole.admin,
                        onTap: () => _handleRoleSelection(UserRole.admin),
                      ),
                      const SizedBox(height: 24),
                      if (_selectedRole != null)
                        FilledButton(
                          onPressed: () => context.push(
                            '/signup?role=${_selectedRole!.name}',
                          ),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            'Continue as ${_selectedRole?.name}',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: selected
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.2),
                  color.withValues(alpha: 0.1),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              selected ? color : t.colorScheme.outline.withValues(alpha: 0.3),
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: selected ? color : color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: selected ? t.colorScheme.onPrimary : color,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: selected ? color : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: t.textTheme.bodySmall?.copyWith(
                        color: t.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle : Icons.chevron_right,
                color: selected ? color : t.colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
