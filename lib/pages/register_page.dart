import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/messages.dart';
import '../utils/validators.dart';
import '../widgets/auth_layout.dart';
import '../widgets/loading_button.dart';
import '../widgets/password_field.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.auth});

  final AuthService? auth;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late final _auth = widget.auth ?? AuthService();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.register(_email.text, _password.text);
      if (!mounted) return;
      showMessage(context, 'Account created! Please log in.');
      _goToLogin();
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
      appBarTitle: 'New Account',
      heading: 'Join the hive',
      icon: Icons.person_add,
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
              validator: Validators.newPassword,
            ),
            const SizedBox(height: 16),
            PasswordField(
              controller: _confirm,
              label: 'Confirm Password',
              validator: (v) => Validators.confirmPassword(v, _password.text),
            ),
            const SizedBox(height: 24),
            LoadingButton(
              loading: _loading,
              label: 'Create Account',
              onPressed: _register,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _loading ? null : _goToLogin,
              child: const Text('Already have an account? Login'),
            ),
          ],
        ),
      ),
    );
  }
}
