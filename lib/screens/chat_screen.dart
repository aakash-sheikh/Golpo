import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:golpo/models/message_model.dart';
import 'package:golpo/models/user_model.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/message_provider.dart';

class ChatScreen extends StatefulWidget {
  final String chatRoomId;
  final UserModel otherUser;

  const ChatScreen({
    super.key,
    required this.chatRoomId,
    required this.otherUser,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  void sendMessage() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final messageProvider = Provider.of<MessageProvider>(context, listen: false);

    final String text = messageController.text.trim();

    if (text.isEmpty) return;

    final String currentUserId = authProvider.currentUser!.id;

    messageController.clear();

    await messageProvider.sendMessage(
      chatRoomId: widget.chatRoomId,
      senderId: currentUserId,
      receiverId: widget.otherUser.id,
      message: text,
    );

    if (scrollController.hasClients) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final messageProvider = Provider.of<MessageProvider>(context, listen: false);

    final String currentUserId = authProvider.currentUser!.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.otherUser.name,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Color(0xFF7B2FF7),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<MessageModel>>(
              stream: messageProvider.getMessages(widget.chatRoomId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data ?? [];

                if (messages.isEmpty) {
                  return Center(child: Text("Say hello to ${widget.otherUser.name}!"));
                }

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (scrollController.hasClients) {
                    scrollController.jumpTo(scrollController.position.maxScrollExtent);
                  }
                });

                return ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 12.00, vertical: 10.00),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final MessageModel message = messages[index];
                    final bool isMe = message.senderId == currentUserId;

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: EdgeInsets.symmetric(vertical: 4.00),
                        padding: EdgeInsets.symmetric(horizontal: 15.00, vertical: 10.00),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.7,
                        ),
                        decoration: BoxDecoration(
                          gradient: isMe
                              ? LinearGradient(
                                  colors: [Color(0xFF7B2FF7), Color(0xFF2196F3)],
                                )
                              : null,
                          color: isMe ? null : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          message.message,
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Padding(
            padding: EdgeInsets.all(10.00),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: InputDecoration(
                      hintText: "Type a message...",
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

                SizedBox(width: 8.00),

                CircleAvatar(
                  backgroundColor: Color(0xFF7B2FF7),
                  child: IconButton(
                    icon: Icon(Icons.send, color: Colors.white),
                    onPressed: sendMessage,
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