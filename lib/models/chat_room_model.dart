import 'package:cloud_firestore/cloud_firestore.dart';

class ChatRoomModel {
  final String id;
  final List<String> participants;
  final DateTime createdAt;
  final String lastMessage;
  final DateTime lastMessageAt;

  ChatRoomModel({
    required this.id,
    required this.participants,
    required this.createdAt,
    required this.lastMessage,
    required this.lastMessageAt,
  });

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    final createdAtValue = json["createdAt"];
    final lastMessageAtValue = json["lastMessageAt"];

    DateTime createdAt;
    DateTime lastMessageAt;

    if (createdAtValue is Timestamp) {
      createdAt = createdAtValue.toDate();
    } else if (createdAtValue is String) {
      createdAt = DateTime.parse(createdAtValue);
    } else {
      createdAt = DateTime.now();
    }

    if (lastMessageAtValue is Timestamp) {
      lastMessageAt = lastMessageAtValue.toDate();
    } else if (lastMessageAtValue is String) {
      lastMessageAt = DateTime.parse(lastMessageAtValue);
    } else {
      lastMessageAt = DateTime.now();
    }

    return ChatRoomModel(
      id: json["id"] as String,
      participants: List<String>.from(json["participants"]),
      createdAt: createdAt,
      lastMessage: json["lastMessage"] as String? ?? "",
      lastMessageAt: lastMessageAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "participants": participants,
      "createdAt": Timestamp.fromDate(createdAt),
      "lastMessage": lastMessage,
      "lastMessageAt": Timestamp.fromDate(lastMessageAt),
    };
  }
}