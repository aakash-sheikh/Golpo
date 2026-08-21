import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:golpo/models/chat_room_model.dart';
import 'package:golpo/models/user_model.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/chat_provider.dart';
import 'package:golpo/state_management/user_provider.dart';
import 'package:golpo/screens/chat_screen.dart';
import 'package:golpo/screens/create_room_screen.dart';
import 'package:golpo/widgets/glass_card.dart';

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
        child: Text(
          "Please login again.",
          style: TextStyle(color: Colors.white70),
        ),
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
                child: CircularProgressIndicator(color: Colors.white70),
              );
            }

            if (chatSnapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    "Unable to load chats.\n\n${chatSnapshot.error}",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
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
                      color: Colors.white38,
                    ),
                    SizedBox(height: 15),
                    Text(
                      "No chats yet",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Start a conversation from the Users tab.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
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
                    child: CircularProgressIndicator(color: Colors.white70),
                  );
                }

                if (userSnapshot.hasError) {
                  return Center(
                    child: Text(
                      "Unable to load users.\n${userSnapshot.error}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  );
                }

                final users = userSnapshot.data ?? [];

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    final ChatRoomModel chat = chats[index];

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

                    if (otherUser == null) {
                      return _ChatGlassCard(
                        name: "Unknown User",
                        subtitle: chat.lastMessage.isEmpty
                            ? "No messages"
                            : chat.lastMessage,
                        time: "",
                        unreadCount: 0,
                        onTap: null,
                      );
                    }

                    return StreamBuilder<int>(
                      stream: chatProvider.getUnreadCount(
                        chat.id,
                        currentUserId,
                      ),
                      builder: (context, unreadSnapshot) {
                        final int unreadCount = unreadSnapshot.data ?? 0;

                        return _ChatGlassCard(
                          name: otherUser!.name,
                          subtitle: chat.lastMessage.isEmpty
                              ? "No messages yet"
                              : chat.lastMessage,
                          time: _formatTime(chat.lastMessageAt),
                          unreadCount: unreadCount,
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
            );
          },
        ),

        Positioned(
          bottom: 90,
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

  static String _formatTime(DateTime dateTime) {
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
}

class _ChatGlassCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final String time;
  final int unreadCount;
  final VoidCallback? onTap;

  const _ChatGlassCard({
    required this.name,
    required this.subtitle,
    required this.time,
    required this.unreadCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isUnread = unreadCount > 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.00),
      child: GlassCard(
        borderRadius: BorderRadius.circular(24),
        tintOpacity: isUnread ? 0.20 : 0.12,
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
                      name.isNotEmpty ? name[0].toUpperCase() : "?",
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
                          name,
                          style: TextStyle(
                            fontSize: 15.50,
                            fontWeight: isUnread ? FontWeight.bold : FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3.00),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.50,
                            fontWeight: isUnread ? FontWeight.w600 : FontWeight.normal,
                            color: isUnread ? Colors.white : Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8.00),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (time.isNotEmpty)
                        Text(
                          time,
                          style: TextStyle(
                            fontSize: 11.50,
                            color: isUnread ? const Color(0xFFFF8FA8) : Colors.white38,
                            fontWeight: isUnread ? FontWeight.bold : FontWeight.w500,
                          ),
                        ),

                      if (isUnread) ...[
                        const SizedBox(height: 6.00),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7.00, vertical: 2.00),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF5677),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          constraints: const BoxConstraints(minWidth: 20.00),
                          child: Text(
                            unreadCount > 9 ? "9+" : "$unreadCount",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.00,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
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