import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:golpo/models/chat_room_model.dart';
import 'package:golpo/models/user_model.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/chat_provider.dart';
import 'package:golpo/screens/chat_screen.dart';

class ChatsTab extends StatelessWidget {
  const ChatsTab({super.key});

  Future<UserModel?> getOtherUser(List<String> participants, String currentUserId) async {
    final String otherUserId =
        participants.firstWhere((id) => id != currentUserId, orElse: () => "");

    if (otherUserId.isEmpty) return null;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(otherUserId)
        .get();

    if (!doc.exists) return null;

    return UserModel.fromJson(doc.data() as Map<String, dynamic>);
  }

  String formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final isToday = now.year == dateTime.year &&
        now.month == dateTime.month &&
        now.day == dateTime.day;

    if (isToday) {
      final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final period = dateTime.hour >= 12 ? "PM" : "AM";
      return "$hour:$minute $period";
    }

    return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    final String currentUserId = authProvider.currentUser!.id;

    return StreamBuilder<List<ChatRoomModel>>(
      stream: chatProvider.getUserChats(currentUserId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        final chatRooms = snapshot.data ?? [];

        if (chatRooms.isEmpty) {
          return Center(child: Text("No chats yet. Start one from Users tab."));
        }

        return ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 10.00),
          itemCount: chatRooms.length,
          itemBuilder: (context, index) {
            final ChatRoomModel room = chatRooms[index];

            return FutureBuilder<UserModel?>(
              future: getOtherUser(room.participants, currentUserId),
              builder: (context, userSnapshot) {
                if (!userSnapshot.hasData || userSnapshot.data == null) {
                  return SizedBox.shrink();
                }

                final UserModel otherUser = userSnapshot.data!;

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(0xFF7B2FF7),
                    child: Text(
                      otherUser.name.isNotEmpty ? otherUser.name[0].toUpperCase() : "?",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(otherUser.name),
                  subtitle: Text(
                    room.lastMessage.isEmpty ? "No messages yet" : room.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    formatTime(room.lastMessageAt),
                    style: TextStyle(fontSize: 12.00, color: Colors.grey),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          chatRoomId: room.id,
                          otherUser: otherUser,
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
  }
}