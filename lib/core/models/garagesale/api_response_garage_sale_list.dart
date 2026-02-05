import 'garage_sale_list_response.dart';
import '../auth/api_response.dart';

class ApiResponseGarageSaleListResponse extends ApiResponse {
  final List<GarageSaleListResponse>? garageSales;

  ApiResponseGarageSaleListResponse({
    required super.success,
    this.garageSales,
    super.message,
    super.errorCode,
  });

  factory ApiResponseGarageSaleListResponse.fromJson(Map<String, dynamic> json) {
    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseGarageSaleListResponse(
      success: json['statusCode'] == 200,
      garageSales: json['data'] != null
          ? (json['data'] as List)
              .map((e) => GarageSaleListResponse.fromJson(e))
              .toList()
          : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
