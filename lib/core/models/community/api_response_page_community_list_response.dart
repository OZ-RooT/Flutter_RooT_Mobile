import 'page_community_list_response.dart';
import '../auth/api_response.dart';

class ApiResponsePageCommunityListResponse extends ApiResponse {
  final PageCommunityListResponse? pageData;

  ApiResponsePageCommunityListResponse({
    required super.success,
    this.pageData,
    super.message,
    super.errorCode,
  });

  factory ApiResponsePageCommunityListResponse.fromJson(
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

    return ApiResponsePageCommunityListResponse(
      success: json['statusCode'] == 200,
      pageData: json['data'] != null
          ? PageCommunityListResponse.fromJson(json['data'])
          : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
