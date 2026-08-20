import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:golpo/models/chat_room_model.dart';
import 'package:golpo/models/user_model.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/chat_provider.dart';
import 'package:golpo/state_management/user_provider.dart';
import 'package:golpo/screens/chat_screen.dart';
import 'package:golpo/screens/create_room_screen.dart';

class ChatsTab extends StatelessWidget {
  const ChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(
      context,
      listen: false,
    );

    final String? currentUserId = authProvider.currentUser?.id;

    if (currentUserId == null) {
      return const Center(
        child: Text("Please login again."),
      );
    }

    final chatProvider = Provider.of<ChatProvider>(
      context,
      listen: false,
    );

    final userProvider = Provider.of<UserProvider>(
      context,
      listen: false,
    );

    return Stack(
      children: [
        StreamBuilder<List<ChatRoomModel>>(
          stream: chatProvider.getUserChats(currentUserId),
          builder: (context, chatSnapshot) {
            if (chatSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (chatSnapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    "Unable to load chats.\n\n${chatSnapshot.error}",
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final chats = chatSnapshot.data ?? [];

            if (chats.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline,
                      size: 70,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 15),
                    Text(
                      "No chats yet",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Start a conversation from the Users tab.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }

            return StreamBuilder<List<UserModel>>(
              stream: userProvider.getAllUsersExcept(currentUserId),
              builder: (context, userSnapshot) {
                if (userSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (userSnapshot.hasError) {
                  return Center(
                    child: Text(
                      "Unable to load users.\n${userSnapshot.error}",
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                final users = userSnapshot.data ?? [];

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                  ),
                  itemCount: chats.length,
                  separatorBuilder: (context, index) {
                    return const Divider(
                      height: 1,
                      indent: 80,
                    );
                  },
                  itemBuilder: (context, index) {
                    final ChatRoomModel chat = chats[index];

                    // Find the other participant
                    final otherUserId = chat.participants.firstWhere(
                      (id) => id != currentUserId,
                      orElse: () => "",
                    );

                    UserModel? otherUser;

                    for (final user in users) {
                      if (user.id == otherUserId) {
                        otherUser = user;
                        break;
                      }
                    }

                    // If the other user's account no longer exists
                    if (otherUser == null) {
                      return ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFFF5677),
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
                        ),
                        title: const Text("Unknown User"),
                        subtitle: Text(
                          chat.lastMessage.isEmpty
                              ? "No messages"
                              : chat.lastMessage,
                        ),
                      );
                    }

                    return _ChatTile(
                      chat: chat,
                      otherUser: otherUser,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ChatScreen(
                              chatRoomId: chat.id,
                              otherUser: otherUser!,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        ),

        Positioned(
          bottom: 20,
          right: 20,
          child: FloatingActionButton(
            heroTag: "createRoomFab",
            backgroundColor: const Color(0xFFFF5677),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CreateRoomScreen(),
                ),
              );
            },
            child: const Icon(Icons.add_comment, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _ChatTile extends StatelessWidget {
  final ChatRoomModel chat;
  final UserModel otherUser;
  final VoidCallback onTap;

  const _ChatTile({
    required this.chat,
    required this.otherUser,
    required this.onTap,
  });

  String formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute;

    final displayHour = hour == 0
        ? 12
        : hour > 12
            ? hour - 12
            : hour;

    final period = hour >= 12 ? "PM" : "AM";

    return "$displayHour:${minute.toString().padLeft(2, '0')} $period";
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),

      leading: CircleAvatar(
        radius: 27,
        backgroundColor: const Color(0xFFFF5677),
        child: Text(
          otherUser.name.isNotEmpty
              ? otherUser.name[0].toUpperCase()
              : "?",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      title: Text(
        otherUser.name,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),

      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          chat.lastMessage.isEmpty
              ? "No messages yet"
              : chat.lastMessage,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.grey.shade600,
          ),
        ),
      ),

      trailing: Text(
        formatTime(chat.lastMessageAt),
        style: TextStyle(
          fontSize: 11,
          color: Colors.grey.shade600,
        ),
      ),

      onTap: onTap,
    );
  }
}