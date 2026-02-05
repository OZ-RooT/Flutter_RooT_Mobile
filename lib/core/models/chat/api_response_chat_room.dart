import 'chat_room.dart';

class ApiResponseChatRoom {
  final bool success;
  final ChatRoom? data;
  final String? message;

  ApiResponseChatRoom({
    required this.success,
    this.data,
    this.message,
  });

  factory ApiResponseChatRoom.fromJson(Map<String, dynamic> json) {
    return ApiResponseChatRoom(
      success: json['success'] ?? false,
      data: json['data'] != null ? ChatRoom.fromJson(json['data']) : null,
      message: json['message'],
    );
  }
}
