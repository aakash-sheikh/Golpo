import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String message;
  final DateTime timestamp;
  final bool seen;
  final String messageType;

  // userId -> reaction emoji
  final Map<String, String> reactions;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.timestamp,
    this.seen = false,
    this.messageType = "text",
    this.reactions = const {},
  });

  factory MessageModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final timestampValue =
        json["timestamp"];

    DateTime timestamp;

    if (timestampValue is Timestamp) {
      timestamp = timestampValue.toDate();
    } else if (timestampValue is String) {
      timestamp = DateTime.parse(
        timestampValue,
      );
    } else {
      timestamp = DateTime.now();
    }

    // ==========================================================
    // REACTIONS
    // ==========================================================

    final Map<String, String> reactions = {};

    final dynamic reactionData =
        json["reactions"];

    if (reactionData is Map) {
      reactionData.forEach(
        (key, value) {
          if (key != null &&
              value != null) {
            reactions[key.toString()] =
                value.toString();
          }
        },
      );
    }

    return MessageModel(
      id: json["id"] as String? ?? "",
      senderId:
          json["senderId"] as String? ?? "",
      receiverId:
          json["receiverId"] as String? ?? "",
      message:
          json["message"] as String? ?? "",
      timestamp: timestamp,
      seen:
          json["seen"] as bool? ?? false,
      messageType:
          json["messageType"] as String? ??
              "text",
      reactions: reactions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "senderId": senderId,
      "receiverId": receiverId,
      "message": message,
      "timestamp":
          Timestamp.fromDate(timestamp),
      "seen": seen,
      "messageType": messageType,
      "reactions": reactions,
    };
  }
}