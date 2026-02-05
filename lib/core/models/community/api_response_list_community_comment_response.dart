import 'community_comment_response.dart';
import '../auth/api_response.dart';

class ApiResponseListCommunityCommentResponse extends ApiResponse {
  final List<CommunityCommentResponse>? comments;

  ApiResponseListCommunityCommentResponse({
    required super.success,
    this.comments,
    super.message,
    super.errorCode,
  });

  factory ApiResponseListCommunityCommentResponse.fromJson(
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

    return ApiResponseListCommunityCommentResponse(
      success: json['statusCode'] == 200,
      comments: json['data'] != null
          ? (json['data'] as List)
              .map((e) => CommunityCommentResponse.fromJson(e))
              .toList()
          : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
