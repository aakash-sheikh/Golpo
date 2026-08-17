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
    return ChatRoomModel(
      id: json["id"],
      participants: List<String>.from(json["participants"]),
      createdAt: DateTime.parse(json["createdAt"]),
      lastMessage: json["lastMessage"] ?? "",
      lastMessageAt: DateTime.parse(json["lastMessageAt"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "participants": participants,
    "createdAt": createdAt.toIso8601String(),
    "lastMessage": lastMessage,
    "lastMessageAt": lastMessageAt.toIso8601String(),
  };
}