import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:golpo/screens/users_tab.dart';
import 'package:golpo/screens/chats_tab.dart';
import 'package:golpo/screens/profile_tab.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/widgets/glass_card.dart';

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
      UsersTab(),
      ChatsTab(),
      ProfileTab(),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF160B2E),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,

        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Image.asset(
            'assets/images/golpo_logo.png',
            fit: BoxFit.contain,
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

      body: Stack(
        children: [
          // Deep purple base gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF160B2E),
                  Color(0xFF2A1049),
                  Color(0xFF3B1454),
                ],
              ),
            ),
          ),

          // Glow - top right
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0xFFFF5677).withValues(alpha: 0.35),
                    Color(0xFFFF5677).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          // Glow - bottom left
          Positioned(
            bottom: -100,
            left: -80,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0xFF7B2FF7).withValues(alpha: 0.30),
                    Color(0xFF7B2FF7).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          // Actual tab content
          SafeArea(
            child: tabs[currentIndex],
          ),
        ],
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: GlassCard(
          borderRadius: BorderRadius.circular(28),
          tintOpacity: 0.14,
          child: Theme(
            data: Theme.of(context).copyWith(
              canvasColor: Colors.transparent,
            ),
            child: BottomNavigationBar(
              currentIndex: currentIndex,
              backgroundColor: Colors.transparent,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: const Color(0xFFFF8FA8),
              unselectedItemColor: Colors.white54,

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
          ),
        ),
      ),
    );
  }
}