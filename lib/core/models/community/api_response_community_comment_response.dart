import 'community_comment_response.dart';
import '../auth/api_response.dart';

class ApiResponseCommunityCommentResponse extends ApiResponse {
  final CommunityCommentResponse? comment;

  ApiResponseCommunityCommentResponse({
    required super.success,
    this.comment,
    super.message,
    super.errorCode,
  });

  factory ApiResponseCommunityCommentResponse.fromJson(
      Map<String, dynamic> json) {
    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseCommunityCommentResponse(
      success: json['statusCode'] == 200,
      comment: json['data'] != null
          ? CommunityCommentResponse.fromJson(json['data'])
          : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
