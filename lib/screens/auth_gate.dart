import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/screens/register_screen.dart';
import 'package:golpo/screens/home_shell.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<bool> autoLoginFuture;

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    autoLoginFuture = authProvider.tryAutoLogin();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: autoLoginFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: Color(0xFF7B2FF7),
            body: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          );
        }

        final bool loggedIn = snapshot.data ?? false;
        return loggedIn ? const HomeShell() : const RegisterScreen();
      },
    );
  }
}