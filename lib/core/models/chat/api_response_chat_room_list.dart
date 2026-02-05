import 'chat_room.dart';

class ApiResponseChatRoomList {
  final bool success;
  final List<ChatRoom>? data;
  final String? message;

  ApiResponseChatRoomList({
    required this.success,
    this.data,
    this.message,
  });

  factory ApiResponseChatRoomList.fromJson(Map<String, dynamic> json) {
    return ApiResponseChatRoomList(
      success: json['success'] ?? false,
      data: json['data'] != null
          ? (json['data'] as List).map((e) => ChatRoom.fromJson(e)).toList()
          : null,
      message: json['message'],
    );
  }
}
