import 'community_post_response.dart';
import '../auth/api_response.dart';

class ApiResponseCommunityPostResponse extends ApiResponse {
  final CommunityPostResponse? post;

  ApiResponseCommunityPostResponse({
    required super.success,
    this.post,
    super.message,
    super.errorCode,
  });

  factory ApiResponseCommunityPostResponse.fromJson(Map<String, dynamic> json) {
    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseCommunityPostResponse(
      success: json['statusCode'] == 200,
      post: json['data'] != null
          ? CommunityPostResponse.fromJson(json['data'])
          : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
