import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/screens/login_screen.dart';
import 'package:golpo/screens/home_shell.dart';
import 'package:golpo/widgets/glossy_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  void submitRegister() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Please fill all fields")));
      return;
    }

    final bool success = await authProvider.register(
      nameController.text.trim(),
      emailController.text.trim(),
      passwordController.text.trim(),
    );

    if (success) {
      if (!context.mounted) return;
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (context) => HomeShell()));
    } else {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? "Registration failed"),
        ),
      );
    }
  }

  void navigateToLogin() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (context) => LoginScreen()));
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
            colors: [Color(0xFFFF8C6B), Color(0xFFFF5677)],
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
                    "Start your story with GOLPO",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.00,
                      fontWeight: FontWeight.bold,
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
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        hintText: "Name",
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
                          color: Colors.black.withValues(alpha: 0.08),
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
                            child: Icon(Icons.email, color: Color(0xFFFF5677)),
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
                          color: Colors.black.withValues(alpha: 0.08),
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
                    label: "SIGN UP",
                    isLoading: authProvider.isLoading,
                    onPressed: submitRegister,
                    gradientColors: [Color(0xFFFF8C6B), Color(0xFFFF5677)],
                    shadowColor: Colors.black.withValues(alpha: 0.25),
                  ),

                  SizedBox(height: 20.00),

                  TextButton(
                    onPressed: navigateToLogin,
                    child: Text(
                      "Already have an account? Login",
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
