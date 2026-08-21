import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:golpo/models/message_model.dart';
import 'package:golpo/models/user_model.dart';
import 'package:golpo/state_management/auth_provider.dart';
import 'package:golpo/state_management/message_provider.dart';
import 'package:golpo/state_management/chat_provider.dart';
import 'package:golpo/widgets/glass_card.dart';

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

  bool _isCurrentlyTyping = false;
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final messageProvider = Provider.of<MessageProvider>(context, listen: false);

    final String currentUserId = authProvider.currentUser!.id;

    messageProvider.markMessagesAsSeen(widget.chatRoomId, currentUserId);
  }

  @override
  void dispose() {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    chatProvider.setTypingStatus(
      widget.chatRoomId,
      authProvider.currentUser!.id,
      false,
    );

    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void onMessageChanged(String text) {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final String currentUserId = authProvider.currentUser!.id;
    final bool nowTyping = text.trim().isNotEmpty;

    if (nowTyping != _isCurrentlyTyping) {
      _isCurrentlyTyping = nowTyping;
      chatProvider.setTypingStatus(widget.chatRoomId, currentUserId, nowTyping);
    }
  }

  void sendMessage() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final messageProvider = Provider.of<MessageProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    final String text = messageController.text.trim();

    if (text.isEmpty) return;

    final String currentUserId = authProvider.currentUser!.id;

    messageController.clear();

    _isCurrentlyTyping = false;
    await chatProvider.setTypingStatus(widget.chatRoomId, currentUserId, false);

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
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    final String currentUserId = authProvider.currentUser!.id;

    return Scaffold(
      backgroundColor: const Color(0xFF160B2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(widget.otherUser.id)
              .snapshots(),
          builder: (context, userSnapshot) {
            return StreamBuilder<String>(
              stream: chatProvider.getTypingStatus(widget.chatRoomId),
              builder: (context, typingSnapshot) {
                final String typingUserId = typingSnapshot.data ?? "";
                final bool otherUserTyping = typingUserId == widget.otherUser.id;

                bool isOnline = false;

                if (userSnapshot.hasData && userSnapshot.data!.exists) {
                  final data = userSnapshot.data!.data() as Map<String, dynamic>;
                  isOnline = data["isOnline"] as bool? ?? false;
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.otherUser.name,
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      otherUserTyping
                          ? "typing..."
                          : (isOnline ? "Online" : "Offline"),
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12.00,
                        fontStyle: otherUserTyping ? FontStyle.italic : FontStyle.normal,
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
      body: Stack(
        children: [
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

          Positioned(
            top: 100,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Color(0xFFFF5677).withValues(alpha: 0.25),
                    Color(0xFFFF5677).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          Column(
            children: [
              Expanded(
                child: StreamBuilder<List<MessageModel>>(
                  stream: messageProvider.getMessages(widget.chatRoomId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white70),
                      );
                    }

                    final messages = snapshot.data ?? [];

                    if (messages.isEmpty) {
                      return Center(
                        child: Text(
                          "Say hello to ${widget.otherUser.name}!",
                          style: const TextStyle(color: Colors.white54),
                        ),
                      );
                    }

                    final bool isNewMessage = messages.length > _lastMessageCount;
                    _lastMessageCount = messages.length;

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (isNewMessage && scrollController.hasClients) {
                        scrollController.jumpTo(scrollController.position.maxScrollExtent);
                      }

                      messageProvider.markMessagesAsSeen(widget.chatRoomId, currentUserId);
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
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.7,
                            ),
                            child: isMe
                                ? Container(
                                    padding: EdgeInsets.symmetric(horizontal: 15.00, vertical: 10.00),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [Color(0xFFFF8C6B), Color(0xFFFF5677)],
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    child: _bubbleContent(message, isMe),
                                  )
                                : GlassCard(
                                    borderRadius: BorderRadius.circular(18),
                                    padding: EdgeInsets.symmetric(horizontal: 15.00, vertical: 10.00),
                                    child: _bubbleContent(message, isMe),
                                  ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              Padding(
                padding: EdgeInsets.fromLTRB(
                  10.00,
                  10.00,
                  10.00,
                  10.00 + MediaQuery.of(context).padding.bottom,
                ),
                child: GlassCard(
                  borderRadius: BorderRadius.circular(28),
                  tintOpacity: 0.16,
                  padding: EdgeInsets.symmetric(horizontal: 8.00, vertical: 4.00),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: messageController,
                          onChanged: onMessageChanged,
                          style: TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText: "Type a message...",
                            hintStyle: TextStyle(color: Colors.white54),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(horizontal: 14.00, vertical: 12.00),
                          ),
                        ),
                      ),

                      CircleAvatar(
                        backgroundColor: Color(0xFFFF5677),
                        child: IconButton(
                          icon: Icon(Icons.send, color: Colors.white),
                          onPressed: sendMessage,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bubbleContent(MessageModel message, bool isMe) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message.message,
          style: TextStyle(
            color: Colors.white,
          ),
        ),

        if (isMe) ...[
          SizedBox(height: 4.00),
          Icon(
            message.seen ? Icons.done_all : Icons.done,
            size: 14.00,
            color: message.seen ? Colors.lightBlueAccent : Colors.white70,
          ),
        ],
      ],
    );
  }
}