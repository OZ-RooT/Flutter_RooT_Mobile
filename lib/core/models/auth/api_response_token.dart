import 'token_response.dart';

class ApiResponseToken {
  final bool success;
  final TokenResponse? data;
  final String? message;
  final String? errorCode;

  ApiResponseToken({
    required this.success,
    this.data,
    this.message,
    this.errorCode,
  });

  factory ApiResponseToken.fromJson(Map<String, dynamic> json) {
    final statusCode = json['statusCode'];
    bool success;
    if (json.containsKey('success')) {
      success = json['success'] == true;
    } else if (statusCode is int) {
      success = statusCode == 0 || (statusCode >= 200 && statusCode < 300);
    } else if (statusCode is String) {
      final parsed = int.tryParse(statusCode);
      success = parsed != null && (parsed == 0 || (parsed >= 200 && parsed < 300));
    } else {
      success = false;
    }

    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseToken(
      success: success,
      data: json['data'] != null ? TokenResponse.fromJson(json['data']) : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
