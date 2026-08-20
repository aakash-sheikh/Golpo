import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/screens/register_screen.dart';
import 'package:golpo/screens/home_shell.dart';
import 'package:golpo/widgets/glossy_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void submitLogin() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    final bool success = await authProvider.login(
      emailController.text.trim(),
      passwordController.text.trim(),
    );

    if (success) {
      if (!context.mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => HomeShell()),
      );
    } else {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authProvider.errorMessage ?? "Login failed")),
      );
    }
  }

  void navigateToRegister() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFF8C6B),
              Color(0xFFFF5677),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 30.00),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/golpo_logo.png',
                    width: 160,
                    height: 160,
                    fit: BoxFit.contain,
                  ),

                  SizedBox(height: 5.00),

                  Text(
                    "Welcome back",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15.00,
                    ),
                  ),

                  SizedBox(height: 40.00),

                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.00),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: "Email",
                        border: InputBorder.none,
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(6.00),
                          child: CircleAvatar(
                            backgroundColor: Color(0xFFFFEDE8),
                            child: Icon(Icons.person, color: Color(0xFFFF5677)),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 15.00),

                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20.00),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: "Password",
                        border: InputBorder.none,
                        prefixIcon: Padding(
                          padding: EdgeInsets.all(6.00),
                          child: CircleAvatar(
                            backgroundColor: Color(0xFFFFEDE8),
                            child: Icon(Icons.lock, color: Color(0xFFFF5677)),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 25.00),

                  GlossyButton(
                    label: "LOGIN",
                    isLoading: authProvider.isLoading,
                    onPressed: submitLogin,
                    gradientColors: [Color(0xFFFF8C6B), Color(0xFFFF5677)],
                    shadowColor: Colors.black.withOpacity(0.25),
                  ),

                  SizedBox(height: 20.00),

                  TextButton(
                    onPressed: navigateToRegister,
                    child: Text(
                      "Don't have an account? Sign Up",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}