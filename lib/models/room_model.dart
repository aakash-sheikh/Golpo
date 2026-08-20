import 'package:cloud_firestore/cloud_firestore.dart';

class RoomModel {
  final String id;
  final String name;
  final String createdBy;
  final List<String> participants;
  final String backgroundColor;
  final String backgroundUrl;
  final DateTime createdAt;

  RoomModel({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.participants,
    this.backgroundColor = "",
    this.backgroundUrl = "",
    required this.createdAt,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    final createdAtValue = json["createdAt"];

    DateTime createdAt;

    if (createdAtValue is Timestamp) {
      createdAt = createdAtValue.toDate();
    } else if (createdAtValue is String) {
      createdAt = DateTime.parse(createdAtValue);
    } else {
      createdAt = DateTime.now();
    }

    return RoomModel(
      id: json["id"] as String,
      name: json["name"] as String,
      createdBy: json["createdBy"] as String,
      participants: List<String>.from(json["participants"] ?? []),
      backgroundColor: json["backgroundColor"] as String? ?? "",
      backgroundUrl: json["backgroundUrl"] as String? ?? "",
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "createdBy": createdBy,
      "participants": participants,
      "backgroundColor": backgroundColor,
      "backgroundUrl": backgroundUrl,
      "createdAt": Timestamp.fromDate(createdAt),
    };
  }
}