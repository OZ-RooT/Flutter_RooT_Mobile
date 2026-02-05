import 'user_response.dart';

class ApiResponseUser {
  final bool success;
  final UserResponse? data;
  final String? message;
  final String? errorCode;

  ApiResponseUser({
    required this.success,
    this.data,
    this.message,
    this.errorCode,
  });

  factory ApiResponseUser.fromJson(Map<String, dynamic> json) {
    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseUser(
      success: json['success'] ?? false,
      data: json['data'] != null ? UserResponse.fromJson(json['data']) : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}