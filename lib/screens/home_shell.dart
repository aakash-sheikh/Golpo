import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:golpo/screens/users_tab.dart';
import 'package:golpo/screens/chats_tab.dart';
import 'package:golpo/screens/profile_tab.dart';
import 'package:golpo/state_management/auth_provider.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    final List<Widget> tabs = [
      const UsersTab(),
      const ChatsTab(),
      const ProfileTab(),
    ];

    final List<String> titles = [
      "Users",
      "Chats",
      "Profile",
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF7B2FF7),
        elevation: 0,

        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            'assets/images/golpo_logo.png',
            fit: BoxFit.contain,
          ),
        ),

        title: Text(
          titles[currentIndex] == "Users"
              ? "GOLPO"
              : titles[currentIndex],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Center(
                child: Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),

      body: tabs[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: const Color(0xFF7B2FF7),

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: "Users",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble),
            label: "Chats",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}