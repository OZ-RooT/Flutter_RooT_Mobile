import 'community_response.dart';
import '../auth/api_response.dart';

class ApiResponseCommunityResponse extends ApiResponse {
  final CommunityResponse? community;

  ApiResponseCommunityResponse({
    required super.success,
    this.community,
    super.message,
    super.errorCode,
  });

  factory ApiResponseCommunityResponse.fromJson(Map<String, dynamic> json) {
    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseCommunityResponse(
      success: json['statusCode'] == 200,
      community: json['data'] != null
          ? CommunityResponse.fromJson(json['data'])
          : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
