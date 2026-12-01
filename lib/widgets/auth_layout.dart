import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shared layout for the Login and New Account pages.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.appBarTitle,
    required this.heading,
    required this.icon,
    required this.child,
  });

  final String appBarTitle;
  final String heading;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 42,
                      backgroundColor: AppTheme.honey,
                      child: Icon(icon, size: 40, color: AppTheme.forest),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    heading,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 28),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
