import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/state_management/settings_provider.dart';
import 'package:golpo/widgets/glass_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const Color primaryColor = Color(0xFFFF5677);

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF160B2E),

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
                    primaryColor.withValues(alpha: 0.30),
                    primaryColor.withValues(alpha: 0.0),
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
                    Color(0xFF7B2FF7).withValues(alpha: 0.28),
                    Color(0xFF7B2FF7).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // ==================================================
                // HEADER
                // ==================================================

                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    18,
                    12,
                    20,
                    18,
                  ),
                  child: Row(
                    children: [
                      // Back button
                      GlassCard(
                        borderRadius: BorderRadius.circular(21),
                        tintOpacity: 0.14,
                        child: SizedBox(
                          width: 42,
                          height: 42,
                          child: IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              size: 20,
                            ),
                            color: Colors.white,
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ),

                      const SizedBox(width: 14),

                      const Text(
                        "Settings",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                // ==================================================
                // SETTINGS CONTENT
                // ==================================================

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      25,
                    ),
                    child: Column(
                      children: [
                        // ==========================================
                        // PREFERENCES CONTAINER
                        // ==========================================

                        GlassCard(
                          borderRadius: BorderRadius.circular(28),
                          tintOpacity: 0.12,
                          padding: const EdgeInsets.fromLTRB(
                            14,
                            18,
                            14,
                            14,
                          ),
                          child: Column(
                            children: [
                              // Section title
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    left: 8,
                                    bottom: 12,
                                  ),
                                  child: Text(
                                    "Preferences",
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),

                              // Notifications
                              _SettingItem(
                                icon: Icons.notifications_outlined,
                                title: "Notifications",
                                subtitle:
                                    "Receive notifications for new messages",
                                trailing: Switch(
                                  value: settings.notificationsEnabled,
                                  activeThumbColor: primaryColor,
                                  onChanged: (value) {
                                    settings.setNotifications(value);
                                  },
                                ),
                              ),

                              const SizedBox(height: 8),

                              // Dark mode
                              _SettingItem(
                                icon: Icons.dark_mode_outlined,
                                title: "Dark Mode",
                                subtitle:
                                    "Change the appearance of GOLPO",
                                trailing: Switch(
                                  value: settings.darkModeEnabled,
                                  activeThumbColor: primaryColor,
                                  onChanged: (value) {
                                    settings.setDarkMode(value);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // ==========================================
                        // ABOUT CONTAINER
                        // ==========================================

                        GlassCard(
                          borderRadius: BorderRadius.circular(28),
                          tintOpacity: 0.12,
                          padding: const EdgeInsets.fromLTRB(
                            14,
                            18,
                            14,
                            14,
                          ),
                          child: Column(
                            children: [
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    left: 8,
                                    bottom: 12,
                                  ),
                                  child: Text(
                                    "About",
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),

                              // About GOLPO
                              _SettingItem(
                                icon: Icons.info_outline,
                                title: "About GOLPO",
                                subtitle: "Version 1.0.0",
                                trailing: const Icon(
                                  Icons.chevron_right,
                                  size: 22,
                                  color: Colors.white54,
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
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ==========================================
                        // VERSION
                        // ==========================================

                        Text(
                          "GOLPO",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white38,
                            letterSpacing: 1.2,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          "Version 1.0.0",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SETTING ITEM
// ============================================================

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SettingItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF5677).withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_outlined,
                  size: 21,
                  color: Color(0xFFFF5677),
                ),
              ),

              const SizedBox(width: 13),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Right side
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}