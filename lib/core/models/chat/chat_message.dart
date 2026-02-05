class ChatMessage {
  final int? id;
  final int chatRoomId;
  final int senderId;
  final String senderName;
  final String message;
  final DateTime createdAt;
  final bool isSent;
  final bool isMine;

  ChatMessage({
    this.id,
    required this.chatRoomId,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.createdAt,
    this.isSent = true,
    required this.isMine,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, int currentUserId) {
    final senderId = json['senderId'];
    return ChatMessage(
      id: json['id'],
      chatRoomId: json['chatRoomId'],
      senderId: senderId,
      senderName: json['senderName'] ?? '',
      message: json['message'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      isSent: true,
      isMine: senderId == currentUserId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'chatRoomId': chatRoomId,
      'senderId': senderId,
      'senderName': senderName,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  ChatMessage copyWith({
    int? id,
    bool? isSent,
    bool? isMine,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      chatRoomId: chatRoomId,
      senderId: senderId,
      senderName: senderName,
      message: message,
      createdAt: createdAt,
      isSent: isSent ?? this.isSent,
      isMine: isMine ?? this.isMine,
    );
  }
}
