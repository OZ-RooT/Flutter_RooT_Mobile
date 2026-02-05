import 'page_community_comment_list_response.dart';
import '../auth/api_response.dart';

class ApiResponsePageCommunityCommentListResponse extends ApiResponse {
  final PageCommunityCommentListResponse? pageData;

  ApiResponsePageCommunityCommentListResponse({
    required super.success,
    this.pageData,
    super.message,
    super.errorCode,
  });

  factory ApiResponsePageCommunityCommentListResponse.fromJson(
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

    return ApiResponsePageCommunityCommentListResponse(
      success: json['statusCode'] == 200,
      pageData: json['data'] != null
          ? PageCommunityCommentListResponse.fromJson(json['data'])
          : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
