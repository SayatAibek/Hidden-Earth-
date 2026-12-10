import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_notifier.dart';
import '../repositories/demo_auth_repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController(
    text: DemoAuthRepository.demoEmail,
  );

  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }

    FocusScope.of(context).unfocus();

    await context.read<AuthNotifier>().login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  // Header displayed above the form.
  Widget _header() {
    return Column(
      children: [
        Icon(
          Icons.travel_explore,
          size: 68,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 20),
        Text(
          'Welcome to Hidden Earth',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text(
          'Sign in with the demo account.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // Email field and validation.
  Widget _emailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(
        labelText: 'Email',
        prefixIcon: Icon(Icons.email_outlined),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || !value.contains('@')) {
          return 'Enter a valid email';
        }
        return null;
      },
    );
  }

  // Password field with visibility toggle.
  Widget _passwordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      onFieldSubmitted: (_) => _signIn(),
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: const Icon(Icons.lock_outline),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: _obscurePassword ? 'Show password' : 'Hide password',
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Enter your password';
        }
        return null;
      },
    );
  }

  // Login button.
  Widget _loginButton(AuthNotifier auth) {
    return FilledButton.icon(
      onPressed: auth.isBusy ? null : _signIn,
      icon: const Icon(Icons.login),
      label: Text(auth.isBusy ? 'Signing in...' : 'Login'),
    );
  }

  // Demo account information.
  Widget _demoCredentials() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Demo credentials', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 6),
        Text(
          'Email: '
          'explorer@hiddenearth.demo\n'
          'Password: Explore123!',
        ),
        SizedBox(height: 8),
        Text(
          'Demo mode only. This account does '
          'not protect data stored in MockAPI.',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();

    return Scaffold(
      appBar: AppBar(title: const Text('Login'), centerTitle: true),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(),
                  const SizedBox(height: 30),
                  _emailField(),
                  const SizedBox(height: 16),
                  _passwordField(),
                  if (auth.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      auth.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _loginButton(auth),
                  const SizedBox(height: 24),
                  _demoCredentials(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
