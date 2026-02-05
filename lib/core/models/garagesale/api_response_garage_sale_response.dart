import 'garage_sale_response.dart';
import '../auth/api_response.dart';

class ApiResponseGarageSaleResponse extends ApiResponse {
  final GarageSaleResponse? garageSale;

  ApiResponseGarageSaleResponse({
    required super.success,
    this.garageSale,
    super.message,
    super.errorCode,
  });

  factory ApiResponseGarageSaleResponse.fromJson(Map<String, dynamic> json) {
    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseGarageSaleResponse(
      success: json['statusCode'] == 200,
      garageSale: json['data'] != null ? GarageSaleResponse.fromJson(json['data']) : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
