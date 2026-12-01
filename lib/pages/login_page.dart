import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/messages.dart';
import '../utils/validators.dart';
import '../widgets/auth_layout.dart';
import '../widgets/loading_button.dart';
import '../widgets/password_field.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.auth});

  final AuthService? auth;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final _auth = widget.auth ?? AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _goToRegister() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const RegisterPage()));
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.login(_email.text, _password.text);
      if (!mounted) return;
      showMessage(context, 'Login successful. Welcome!');
      // AuthGate (the first route) now shows the Service page.
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      showMessage(context, AuthService.messageFor(e), isError: true);
    } catch (_) {
      if (!mounted) return;
      showMessage(context, 'Something went wrong. Try again.', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      appBarTitle: 'Login',
      heading: 'Welcome back',
      icon: Icons.lock_open,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              validator: Validators.email,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: _password,
              label: 'Password',
              validator: Validators.loginPassword,
            ),
            const SizedBox(height: 24),
            LoadingButton(loading: _loading, label: 'Login', onPressed: _login),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _loading ? null : _goToRegister,
              child: const Text('New here? Create an account'),
            ),
          ],
        ),
      ),
    );
  }
}
