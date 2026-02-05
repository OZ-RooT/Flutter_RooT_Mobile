import 'product_response.dart';
import '../auth/api_response.dart';

class ApiResponseProductResponse extends ApiResponse {
  final ProductResponse? product;

  ApiResponseProductResponse({
    required super.success,
    this.product,
    super.message,
    super.errorCode,
  });

  factory ApiResponseProductResponse.fromJson(Map<String, dynamic> json) {
    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseProductResponse(
      success: json['statusCode'] == 200,
      product: json['data'] != null ? ProductResponse.fromJson(json['data']) : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
