import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:golpo/models/chat_room_model.dart';

class ChatProvider with ChangeNotifier {
  final CollectionReference chatsCollection =
      FirebaseFirestore.instance.collection('chats');

  String generateChatRoomId(String userA, String userB) {
    List<String> ids = [userA, userB];
    ids.sort();
    return "${ids[0]}_${ids[1]}";
  }

  Future<String> getOrCreateChatRoom(String userA, String userB) async {
    final String chatRoomId = generateChatRoomId(userA, userB);

    final doc = await chatsCollection.doc(chatRoomId).get();

    if (doc.exists) {
      return chatRoomId;
    }

    final ChatRoomModel newRoom = ChatRoomModel(
      id: chatRoomId,
      participants: [userA, userB],
      createdAt: DateTime.now(),
      lastMessage: "",
      lastMessageAt: DateTime.now(),
    );

    await chatsCollection.doc(chatRoomId).set(newRoom.toJson());

    return chatRoomId;
  }

  Stream<List<ChatRoomModel>> getUserChats(String userId) {
    return chatsCollection
        .where("participants", arrayContains: userId)
        .orderBy("lastMessageAt", descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatRoomModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  Future<void> updateLastMessage(String chatRoomId, String message) async {
    await chatsCollection.doc(chatRoomId).update({
      "lastMessage": message,
      "lastMessageAt": Timestamp.fromDate(DateTime.now()),
    });
  }

  // =========================
  // TYPING STATUS
  // =========================
  Future<void> setTypingStatus(String chatRoomId, String userId, bool isTyping) async {
    try {
      await chatsCollection.doc(chatRoomId).update({
        "typingUserId": isTyping ? userId : "",
      });
    } catch (e) {
      debugPrint("SET TYPING STATUS ERROR: $e");
    }
  }

  Stream<String> getTypingStatus(String chatRoomId) {
    return chatsCollection.doc(chatRoomId).snapshots().map((doc) {
      if (!doc.exists) return "";
      final data = doc.data() as Map<String, dynamic>;
      return data["typingUserId"] as String? ?? "";
    });
  }

  // =========================
  // UNREAD COUNT
  // =========================
  Stream<int> getUnreadCount(String chatRoomId, String currentUserId) {
    return chatsCollection
        .doc(chatRoomId)
        .collection('messages')
        .where('senderId', isNotEqualTo: currentUserId)
        .where('seen', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}