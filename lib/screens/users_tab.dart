import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/models/user_model.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/user_provider.dart';
import 'package:golpo/state_management/chat_provider.dart';
import 'package:golpo/screens/chat_screen.dart';
import 'package:golpo/widgets/glass_card.dart';

class UsersTab extends StatefulWidget {
  const UsersTab({super.key});

  @override
  State<UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<UsersTab> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  void openChatWithUser(BuildContext context, UserModel otherUser) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    final String currentUserId = authProvider.currentUser!.id;

    final String chatRoomId =
        await chatProvider.getOrCreateChatRoom(currentUserId, otherUser.id);

    if (!context.mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          chatRoomId: chatRoomId,
          otherUser: otherUser,
        ),
      ),
    );
  }

  List<UserModel> filterUsers(List<UserModel> users) {
    if (searchQuery.trim().isEmpty) return users;

    final String query = searchQuery.trim().toLowerCase();

    return users.where((user) {
      return user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final String currentUserId = authProvider.currentUser!.id;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16.00, 12.00, 16.00, 8.00),
          child: GlassCard(
            borderRadius: BorderRadius.circular(25),
            tintOpacity: 0.14,
            child: TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: "Search by name or email...",
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20.00,
                  vertical: 14.00,
                ),
              ),
            ),
          ),
        ),

        Expanded(
          child: StreamBuilder<List<UserModel>>(
            stream: userProvider.getAllUsersExcept(currentUserId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.white70),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    "Error: ${snapshot.error}",
                    style: const TextStyle(color: Colors.white70),
                  ),
                );
              }

              final List<UserModel> users = filterUsers(snapshot.data ?? []);

              if (users.isEmpty) {
                return Center(
                  child: Text(
                    searchQuery.trim().isEmpty
                        ? "No other users registered yet"
                        : "No users match \"$searchQuery\"",
                    style: const TextStyle(color: Colors.white54),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16.00, 8.00, 16.00, 100.00),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final UserModel user = users[index];

                  return _UserGlassCard(
                    user: user,
                    onTap: () => openChatWithUser(context, user),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _UserGlassCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;

  const _UserGlassCard({
    required this.user,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.00),
      child: GlassCard(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.00, vertical: 12.00),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26.00,
                    backgroundColor: const Color(0xFFFF5677),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : "?",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20.00,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(width: 14.00),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 15.50,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3.00),
                        Text(
                          user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.50,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8.00),

                  Container(
                    padding: const EdgeInsets.all(8.00),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF8C6B), Color(0xFFFF5677)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF5677).withOpacity(0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chat_bubble_outline,
                      color: Colors.white,
                      size: 16.00,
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