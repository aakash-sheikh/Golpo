import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:golpo/models/message_model.dart';
import 'package:golpo/state_management/chat_provider.dart';

class MessageProvider with ChangeNotifier {
  ChatProvider chatProvider;

  MessageProvider({required this.chatProvider});

  CollectionReference messagesCollection(String chatRoomId) {
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages');
  }

  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String receiverId,
    required String message,
  }) async {
    final String id = DateTime.now().microsecondsSinceEpoch.toString();

    final MessageModel newMessage = MessageModel(
      id: id,
      senderId: senderId,
      receiverId: receiverId,
      message: message,
      timestamp: DateTime.now(),
    );

    await messagesCollection(chatRoomId).doc(id).set(newMessage.toJson());

    await chatProvider.updateLastMessage(chatRoomId, message);

    notifyListeners();
  }

  Stream<List<MessageModel>> getMessages(String chatRoomId) {
    return messagesCollection(chatRoomId)
        .orderBy("timestamp", descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}