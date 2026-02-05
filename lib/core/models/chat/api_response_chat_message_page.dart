import 'chat_message.dart';

class ApiResponseChatMessagePage {
  final bool success;
  final PageChatMessage? data;
  final String? message;

  ApiResponseChatMessagePage({
    required this.success,
    this.data,
    this.message,
  });

  factory ApiResponseChatMessagePage.fromJson(Map<String, dynamic> json, {int? currentUserId}) {
    return ApiResponseChatMessagePage(
      success: json['success'] ?? false,
      data: json['data'] != null 
          ? (currentUserId != null 
              ? PageChatMessage.fromJsonWithUserId(json['data'], currentUserId)
              : PageChatMessage.fromJson(json['data']))
          : null,
      message: json['message'],
    );
  }
}

class PageChatMessage {
  final int totalPages;
  final int totalElements;
  final int size;
  final List<ChatMessage> content;
  final int number;
  final bool first;
  final int numberOfElements;
  final bool last;
  final bool empty;

  PageChatMessage({
    required this.totalPages,
    required this.totalElements,
    required this.size,
    required this.content,
    required this.number,
    required this.first,
    required this.numberOfElements,
    required this.last,
    required this.empty,
  });

  factory PageChatMessage.fromJson(Map<String, dynamic> json) {
    return PageChatMessage(
      totalPages: json['totalPages'] ?? 0,
      totalElements: json['totalElements'] ?? 0,
      size: json['size'] ?? 0,
      content: [], 
      number: json['number'] ?? 0,
      first: json['first'] ?? false,
      numberOfElements: json['numberOfElements'] ?? 0,
      last: json['last'] ?? false,
      empty: json['empty'] ?? false,
    );
  }

  static PageChatMessage fromJsonWithUserId(Map<String, dynamic> json, int currentUserId) {
    return PageChatMessage(
      totalPages: json['totalPages'] ?? 0,
      totalElements: json['totalElements'] ?? 0,
      size: json['size'] ?? 0,
      content: json['content'] != null
          ? (json['content'] as List)
              .map((e) => ChatMessage.fromJson(e, currentUserId))
              .toList()
          : [],
      number: json['number'] ?? 0,
      first: json['first'] ?? false,
      numberOfElements: json['numberOfElements'] ?? 0,
      last: json['last'] ?? false,
      empty: json['empty'] ?? false,
    );
  }
}
