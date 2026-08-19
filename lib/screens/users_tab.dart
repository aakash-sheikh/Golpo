import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/models/user_model.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/user_provider.dart';
import 'package:golpo/state_management/chat_provider.dart';
import 'package:golpo/screens/chat_screen.dart';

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
          padding: EdgeInsets.all(12.00),
          child: TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: "Search by name or email...",
              prefixIcon: Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 20.00),
            ),
          ),
        ),

        Expanded(
          child: StreamBuilder<List<UserModel>>(
            stream: userProvider.getAllUsersExcept(currentUserId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text("Error: ${snapshot.error}"));
              }

              final List<UserModel> users = filterUsers(snapshot.data ?? []);

              if (users.isEmpty) {
                return Center(
                  child: Text(
                    searchQuery.trim().isEmpty
                        ? "No other users registered yet"
                        : "No users match \"$searchQuery\"",
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.symmetric(vertical: 10.00),
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final UserModel user = users[index];

                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(0xFF7B2FF7),
                      child: Text(
                        user.name.isNotEmpty ? user.name[0].toUpperCase() : "?",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(user.name),
                    subtitle: Text(user.email),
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