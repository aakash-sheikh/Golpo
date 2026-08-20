import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final DateTime createdAt;
  final bool isOnline;
  final DateTime lastSeen;
  final String? photoUrl;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
    this.isOnline = false,
    DateTime? lastSeen,
    this.photoUrl,
  }) : lastSeen = lastSeen ?? DateTime.now();

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final createdAtValue = json["createdAt"];
    final lastSeenValue = json["lastSeen"];

    DateTime createdAt;
    DateTime lastSeen;

    if (createdAtValue is Timestamp) {
      createdAt = createdAtValue.toDate();
    } else if (createdAtValue is String) {
      createdAt = DateTime.parse(createdAtValue);
    } else {
      createdAt = DateTime.now();
    }

    if (lastSeenValue is Timestamp) {
      lastSeen = lastSeenValue.toDate();
    } else if (lastSeenValue is String) {
      lastSeen = DateTime.parse(lastSeenValue);
    } else {
      lastSeen = DateTime.now();
    }

    return UserModel(
      id: json["id"] as String,
      name: json["name"] as String,
      email: json["email"] as String,
      passwordHash: json["passwordHash"] as String,
      createdAt: createdAt,
      isOnline: json["isOnline"] as bool? ?? false,
      lastSeen: lastSeen,
      photoUrl: json["photoUrl"] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "email": email,
      "passwordHash": passwordHash,
      "createdAt": Timestamp.fromDate(createdAt),
      "isOnline": isOnline,
      "lastSeen": Timestamp.fromDate(lastSeen),
      "photoUrl": photoUrl,
    };
  }
}