import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/state_management/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Settings",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF7B2FF7),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Preferences",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          // Notifications
          Card(
            child: SwitchListTile(
              secondary: const Icon(
                Icons.notifications_outlined,
                color: Color(0xFF7B2FF7),
              ),

              title: const Text(
                "Notifications",
              ),

              subtitle: const Text(
                "Receive notifications for new messages",
              ),

              value: settings.notificationsEnabled,

              onChanged: (value) {
                settings.setNotifications(value);
              },
            ),
          ),

          // Dark Mode
          Card(
            child: SwitchListTile(
              secondary: const Icon(
                Icons.dark_mode_outlined,
                color: Color(0xFF7B2FF7),
              ),

              title: const Text(
                "Dark Mode",
              ),

              subtitle: const Text(
                "Change the appearance of GOLPO",
              ),

              value: settings.darkModeEnabled,

              onChanged: (value) {
                settings.setDarkMode(value);
              },
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            "About",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: ListTile(
              leading: const Icon(
                Icons.info_outline,
                color: Color(0xFF7B2FF7),
              ),

              title: const Text(
                "About GOLPO",
              ),

              subtitle: const Text(
                "Version 1.0.0",
              ),

              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: "GOLPO",
                  applicationVersion: "1.0.0",
                  applicationLegalese: "© 2026 GOLPO",
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}