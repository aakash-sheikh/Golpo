import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/screens/login_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void logout(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return Center(child: Text("Not logged in"));
    }

    return Padding(
      padding: EdgeInsets.all(25.00),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 30.00),

          CircleAvatar(
            radius: 45.00,
            backgroundColor: Color(0xFF7B2FF7),
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : "?",
              style: TextStyle(color: Colors.white, fontSize: 36.00),
            ),
          ),

          SizedBox(height: 20.00),

          Text(
            user.name,
            style: TextStyle(fontSize: 22.00, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 5.00),

          Text(
            user.email,
            style: TextStyle(fontSize: 16.00, color: Colors.grey),
          ),

          SizedBox(height: 40.00),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => logout(context),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 15.00),
                backgroundColor: Colors.red.shade400,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(Icons.logout, color: Colors.white),
              label: Text(
                "Logout",
                style: TextStyle(color: Colors.white, fontSize: 16.00),
              ),
            ),
          ),
        ],
      ),
    );
  }
}