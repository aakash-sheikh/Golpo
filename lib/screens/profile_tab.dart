import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/screens/login_screen.dart';
import 'package:golpo/screens/settings_screen.dart';
import 'package:golpo/widgets/glossy_button.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  Future<void> logout(BuildContext context) async {
    final authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    await authProvider.logout();

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  // --------------------------------------------------
  // SETTINGS
  // --------------------------------------------------

  void openSettings(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }

  // --------------------------------------------------
  // PROFILE PHOTO OPTIONS
  // --------------------------------------------------

  void showPhotoOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              15,
              20,
              25,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Small handle
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Profile Picture",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFF5677),
                    child: Icon(
                      Icons.photo_library_outlined,
                      color: Colors.white,
                    ),
                  ),
                  title: const Text(
                    "Choose from Gallery",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                  ),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);

                    uploadPhoto(
                      context,
                      ImageSource.gallery,
                    );
                  },
                ),

                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFF5677),
                    child: Icon(
                      Icons.camera_alt_outlined,
                      color: Colors.white,
                    ),
                  ),
                  title: const Text(
                    "Take a Photo",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                  ),
                  onTap: () {
                    Navigator.pop(bottomSheetContext);

                    uploadPhoto(
                      context,
                      ImageSource.camera,
                    );
                  },
                ),

                const SizedBox(height: 5),
              ],
            ),
          ),
        );
      },
    );
  }

  // --------------------------------------------------
  // UPLOAD PHOTO
  // --------------------------------------------------

  Future<void> uploadPhoto(
    BuildContext context,
    ImageSource source,
  ) async {
    final authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    final bool success =
        await authProvider.uploadProfilePhoto(source);

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Profile picture updated successfully",
          ),
        ),
      );
    } else if (authProvider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage!,
          ),
        ),
      );
    }
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    if (user == null) {
      return const Center(
        child: Text(
          "Not logged in",
          style: TextStyle(
            fontSize: 16,
          ),
        ),
      );
    }

    final String initial = user.name.isNotEmpty
        ? user.name[0].toUpperCase()
        : "?";

    final Color primaryColor =
        const Color(0xFFFF5677);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // ==================================================
          // PROFILE HEADER
          // ==================================================

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(
              24,
              28,
              24,
              30,
            ),
            child: Column(
              children: [
                // Profile picture
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: primaryColor.withOpacity(0.25),
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 62,
                        backgroundColor: primaryColor,
                        backgroundImage:
                            user.photoUrl != null &&
                                    user.photoUrl!.isNotEmpty
                                ? NetworkImage(
                                    user.photoUrl!,
                                  )
                                : null,
                        child:
                            user.photoUrl == null ||
                                    user.photoUrl!.isEmpty
                                ? Text(
                                    initial,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 46,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  )
                                : null,
                      ),
                    ),

                    // Camera button
                    GestureDetector(
                      onTap: authProvider.isLoading
                          ? null
                          : () =>
                              showPhotoOptions(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context)
                                .scaffoldBackgroundColor,
                            width: 3,
                          ),
                        ),
                        child: authProvider.isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(9),
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 19,
                              ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Name
                Text(
                  user.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 6),

                // Email
                Text(
                  user.email,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),

          // ==================================================
          // PROFILE MENU
          // ==================================================

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            child: Column(
              children: [
                // -------------------------------
                // ACCOUNT SECTION
                // -------------------------------

                _SectionTitle(
                  title: "Account",
                ),

                const SizedBox(height: 8),

                _ProfileMenuItem(
                  icon: Icons.person_outline,
                  title: "Personal Information",
                  subtitle: "View your account information",
                  primaryColor: primaryColor,
                  onTap: () {
                    _showAccountInformation(
                      context,
                      user.name,
                      user.email,
                    );
                  },
                ),

                const SizedBox(height: 10),

                _ProfileMenuItem(
                  icon: Icons.settings_outlined,
                  title: "Settings",
                  subtitle: "Manage your app preferences",
                  primaryColor: primaryColor,
                  onTap: () => openSettings(context),
                ),

                const SizedBox(height: 25),

                // -------------------------------
                // ACTION SECTION
                // -------------------------------

                _SectionTitle(
                  title: "Account Actions",
                ),

                const SizedBox(height: 8),

                GlossyButton(
                  label: "Logout",
                  icon: Icons.logout,
                  onPressed: () => logout(context),
                  gradientColors: [
                    Colors.red.shade300,
                    Colors.red.shade500,
                  ],
                  shadowColor:
                      Colors.red.shade400.withOpacity(0.35),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // ACCOUNT INFORMATION POPUP
  // --------------------------------------------------

  void _showAccountInformation(
    BuildContext context,
    String name,
    String email,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              22,
              18,
              22,
              28,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  "Personal Information",
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 22),

                _InfoRow(
                  icon: Icons.person_outline,
                  title: "Name",
                  value: name,
                ),

                const Divider(height: 28),

                _InfoRow(
                  icon: Icons.email_outlined,
                  title: "Email",
                  value: email,
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ======================================================
// SECTION TITLE
// ======================================================

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.grey.shade600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

// ======================================================
// PROFILE MENU ITEM
// ======================================================

class _ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color primaryColor;
  final VoidCallback onTap;

  const _ProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context)
          .colorScheme
          .surfaceContainerHighest,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          child: Row(
            children: [
              // Icon container
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.12),
                  borderRadius:
                      BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: primaryColor,
                  size: 23,
                ),
              ),

              const SizedBox(width: 14),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              // Arrow
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade500,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================================================
// INFO ROW
// ======================================================

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFFF5677)
                .withOpacity(0.12),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.person_outline,
            color: Color(0xFFFF5677),
            size: 22,
          ),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}