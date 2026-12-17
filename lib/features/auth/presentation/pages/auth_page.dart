import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/theme/input_style.dart';
import '../../../../core/utils/validators.dart';
import '../providers/auth_providers.dart';

/// Login and registration in one screen (toggle at the bottom).
class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _isLogin = true;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _toggleMode() {
    ref.invalidate(authControllerProvider); // clear any old error
    setState(() {
      _isLogin = !_isLogin;
      _confirm.clear();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final controller = ref.read(authControllerProvider.notifier);
    if (_isLogin) {
      await controller.signIn(_email.text, _password.text);
    } else {
      await controller.register(_email.text, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(authControllerProvider);
    final loading = state.isLoading;
    final errorMessage =
        (state.hasError && !loading) ? messageFromError(state.error) : null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(Icons.task_alt_rounded,
                              size: 34, color: scheme.onPrimaryContainer),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('GigTasks',
                          textAlign: TextAlign.center,
                          style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('Plan your gigs. Never miss a deadline.',
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                      const SizedBox(height: 32),
                      Text(_isLogin ? 'Welcome back' : 'Create your account',
                          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      if (errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: scheme.onErrorContainer),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(errorMessage,
                                    style: TextStyle(color: scheme.onErrorContainer)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        controller: _email,
                        enabled: !loading,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: appInputDecoration(context,
                            label: 'Email', icon: Icons.mail_outline),
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _password,
                        enabled: !loading,
                        obscureText: _obscure,
                        textInputAction:
                            _isLogin ? TextInputAction.done : TextInputAction.next,
                        autofillHints: [
                          _isLogin ? AutofillHints.password : AutofillHints.newPassword,
                        ],
                        onFieldSubmitted: (_) {
                          if (_isLogin) _submit();
                        },
                        decoration: appInputDecoration(
                          context,
                          label: 'Password',
                          icon: Icons.lock_outline,
                          suffix: IconButton(
                            tooltip: _obscure ? 'Show password' : 'Hide password',
                            icon: Icon(_obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: Validators.password,
                      ),
                      if (!_isLogin) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _confirm,
                          enabled: !loading,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          decoration: appInputDecoration(context,
                              label: 'Confirm password', icon: Icons.lock_outline),
                          validator: (v) => Validators.confirmPassword(v, _password.text),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: loading ? null : _submit,
                          child: loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5),
                                )
                              : Text(_isLogin ? 'Log in' : 'Create account'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: loading ? null : _toggleMode,
                        child: Text(_isLogin
                            ? "New here? Create an account"
                            : 'Already have an account? Log in'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
