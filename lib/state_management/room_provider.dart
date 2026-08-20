import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:golpo/models/room_model.dart';
import 'package:golpo/models/room_message_model.dart';

class RoomProvider with ChangeNotifier {
  final CollectionReference roomsCollection =
      FirebaseFirestore.instance.collection('rooms');

  Future<String> createRoom({
    required String name,
    required String createdBy,
    required String otherUserId,
  }) async {
    final docRef = roomsCollection.doc();

    final RoomModel newRoom = RoomModel(
      id: docRef.id,
      name: name,
      createdBy: createdBy,
      participants: [createdBy, otherUserId],
      createdAt: DateTime.now(),
    );

    await docRef.set(newRoom.toJson());

    return docRef.id;
  }

  Stream<List<RoomModel>> getUserRooms(String userId) {
    return roomsCollection
        .where("participants", arrayContains: userId)
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RoomModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  Future<void> updateRoomName(String roomId, String newName) async {
    await roomsCollection.doc(roomId).update({"name": newName});
  }

  Future<void> updateRoomBackground({
    required String roomId,
    String? backgroundColor,
    String? backgroundUrl,
  }) async {
    final Map<String, dynamic> updates = {};

    if (backgroundColor != null) {
      updates["backgroundColor"] = backgroundColor;
      updates["backgroundUrl"] = "";
    }

    if (backgroundUrl != null) {
      updates["backgroundUrl"] = backgroundUrl;
      updates["backgroundColor"] = "";
    }

    if (updates.isNotEmpty) {
      await roomsCollection.doc(roomId).update(updates);
    }
  }

  CollectionReference roomMessagesCollection(String roomId) {
    return roomsCollection.doc(roomId).collection('messages');
  }

  Future<void> sendRoomMessage({
    required String roomId,
    required String senderId,
    required String message,
  }) async {
    final String id = DateTime.now().microsecondsSinceEpoch.toString();

    final RoomMessageModel newMessage = RoomMessageModel(
      id: id,
      senderId: senderId,
      message: message,
      type: "text",
      timestamp: DateTime.now(),
    );

    await roomMessagesCollection(roomId).doc(id).set(newMessage.toJson());
  }

  Stream<List<RoomMessageModel>> getRoomMessages(String roomId) {
    return roomMessagesCollection(roomId)
        .orderBy("timestamp", descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => RoomMessageModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}