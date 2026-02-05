import 'garage_sale_detail_response.dart';
import '../auth/api_response.dart';

class ApiResponseGarageSaleDetailResponse extends ApiResponse {
  final GarageSaleDetailResponse? detail;

  ApiResponseGarageSaleDetailResponse({
    required super.success,
    this.detail,
    super.message,
    super.errorCode,
  });

  factory ApiResponseGarageSaleDetailResponse.fromJson(Map<String, dynamic> json) {
    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseGarageSaleDetailResponse(
      success: json['statusCode'] == 200,
      detail: json['data'] != null ? GarageSaleDetailResponse.fromJson(json['data']) : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
