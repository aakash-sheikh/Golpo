import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:golpo/models/message_model.dart';
import 'package:golpo/state_management/chat_provider.dart';

class MessageProvider with ChangeNotifier {
  final ChatProvider chatProvider;

  MessageProvider({
    required this.chatProvider,
  });

  CollectionReference messagesCollection(
    String chatRoomId,
  ) {
    return FirebaseFirestore.instance
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages');
  }

  // ============================================================
  // SEND MESSAGE
  // ============================================================

  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String receiverId,
    required String message,

    // text OR gif
    String messageType = "text",
  }) async {
    final String id =
        DateTime.now()
            .microsecondsSinceEpoch
            .toString();

    final DateTime now =
        DateTime.now();

    final MessageModel newMessage =
        MessageModel(
      id: id,
      senderId: senderId,
      receiverId: receiverId,
      message: message,
      timestamp: now,
      messageType: messageType,
      reactions: const {},
    );

    final FirebaseFirestore firestore =
        FirebaseFirestore.instance;

    final DocumentReference chatRoomRef =
        firestore
            .collection('chats')
            .doc(chatRoomId);

    final DocumentReference messageRef =
        chatRoomRef
            .collection('messages')
            .doc(id);

    final WriteBatch batch =
        firestore.batch();

    // ------------------------------------------------------------
    // SAVE MESSAGE
    // ------------------------------------------------------------

    batch.set(
      messageRef,
      newMessage.toJson(),
    );

    // ------------------------------------------------------------
    // UPDATE CHAT PREVIEW
    // ------------------------------------------------------------

    batch.update(
      chatRoomRef,
      {
        "lastMessage":
            messageType == "gif"
                ? "GIF"
                : message,
        "lastMessageAt":
            Timestamp.fromDate(now),
      },
    );

    await batch.commit();

    notifyListeners();
  }

  // ============================================================
  // GET MESSAGES
  // ============================================================

  Stream<List<MessageModel>> getMessages(
    String chatRoomId,
  ) {
    return messagesCollection(chatRoomId)
        .orderBy(
          "timestamp",
          descending: false,
        )
        .snapshots()
        .map((snapshot) {
      final List<MessageModel> messages =
          snapshot.docs
              .map(
                (doc) =>
                    MessageModel.fromJson(
                  doc.data()
                      as Map<String, dynamic>,
                ),
              )
              .toList();

      messages.sort(
        (a, b) => a.timestamp
            .compareTo(b.timestamp),
      );

      return messages;
    });
  }

  // ============================================================
  // REACT TO MESSAGE
  // ============================================================

  Future<void> toggleReaction({
    required String chatRoomId,
    required String messageId,
    required String userId,
    required String emoji,
  }) async {
    try {
      final DocumentReference messageRef =
          messagesCollection(chatRoomId)
              .doc(messageId);

      final DocumentSnapshot snapshot =
          await messageRef.get();

      if (!snapshot.exists) {
        return;
      }

      final Map<String, dynamic> data =
          snapshot.data()
                  as Map<String, dynamic>;

      final Map<String, dynamic>
          reactions =
          Map<String, dynamic>.from(
        data["reactions"] ?? {},
      );

      // ----------------------------------------------------------
      // SAME REACTION = REMOVE
      // ----------------------------------------------------------

      if (reactions[userId] == emoji) {
        reactions.remove(userId);
      } else {
        // --------------------------------------------------------
        // NEW REACTION / CHANGE REACTION
        // --------------------------------------------------------

        reactions[userId] = emoji;
      }

      await messageRef.update({
        "reactions": reactions,
      });

      notifyListeners();
    } catch (e) {
      debugPrint(
        "REACTION ERROR: $e",
      );
    }
  }

  // ============================================================
  // MARK MESSAGES AS SEEN
  // ============================================================

  Future<void> markMessagesAsSeen(
    String chatRoomId,
    String currentUserId,
  ) async {
    try {
      final snapshot =
          await messagesCollection(
        chatRoomId,
      )
              .where(
                "receiverId",
                isEqualTo: currentUserId,
              )
              .where(
                "seen",
                isEqualTo: false,
              )
              .get();

      if (snapshot.docs.isEmpty) {
        return;
      }

      final WriteBatch batch =
          FirebaseFirestore.instance.batch();

      for (final doc in snapshot.docs) {
        batch.update(
          doc.reference,
          {
            "seen": true,
          },
        );
      }

      await batch.commit();
    } catch (e) {
      debugPrint(
        "MARK MESSAGES AS SEEN ERROR: $e",
      );
    }
  }
}