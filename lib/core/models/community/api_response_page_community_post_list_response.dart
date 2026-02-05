import 'page_community_post_list_response.dart';
import '../auth/api_response.dart';

class ApiResponsePageCommunityPostListResponse extends ApiResponse {
  final PageCommunityPostListResponse? pageData;

  ApiResponsePageCommunityPostListResponse({
    required super.success,
    this.pageData,
    super.message,
    super.errorCode,
  });

  factory ApiResponsePageCommunityPostListResponse.fromJson(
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

    return ApiResponsePageCommunityPostListResponse(
      success: json['statusCode'] == 200,
      pageData: json['data'] != null
          ? PageCommunityPostListResponse.fromJson(json['data'])
          : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
