import 'package:cloud_firestore/cloud_firestore.dart';

class RoomMessageModel {
  final String id;
  final String senderId;
  final String message;
  final String type; // "text" or "image"
  final String imageUrl;
  final DateTime timestamp;

  RoomMessageModel({
    required this.id,
    required this.senderId,
    required this.message,
    this.type = "text",
    this.imageUrl = "",
    required this.timestamp,
  });

  factory RoomMessageModel.fromJson(Map<String, dynamic> json) {
    final timestampValue = json["timestamp"];

    DateTime timestamp;

    if (timestampValue is Timestamp) {
      timestamp = timestampValue.toDate();
    } else if (timestampValue is String) {
      timestamp = DateTime.parse(timestampValue);
    } else {
      timestamp = DateTime.now();
    }

    return RoomMessageModel(
      id: json["id"] as String,
      senderId: json["senderId"] as String,
      message: json["message"] as String? ?? "",
      type: json["type"] as String? ?? "text",
      imageUrl: json["imageUrl"] as String? ?? "",
      timestamp: timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "senderId": senderId,
      "message": message,
      "type": type,
      "imageUrl": imageUrl,
      "timestamp": Timestamp.fromDate(timestamp),
    };
  }
}