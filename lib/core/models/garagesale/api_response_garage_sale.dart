import 'garage_sale.dart';
import '../auth/api_response.dart';

class ApiResponseGarageSale extends ApiResponse {
  final GarageSale? garageSale;

  ApiResponseGarageSale({
    required super.success,
    this.garageSale,
    super.message,
    super.errorCode,
  });

  factory ApiResponseGarageSale.fromJson(Map<String, dynamic> json) {
    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseGarageSale(
      success: json['success'] ?? false,
      garageSale: json['data'] != null ? GarageSale.fromJson(json['data']) : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}

class ApiResponseGarageSaleList extends ApiResponse {
  final List<GarageSale>? garageSales;

  ApiResponseGarageSaleList({
    required super.success,
    this.garageSales,
    super.message,
    super.errorCode,
  });

  factory ApiResponseGarageSaleList.fromJson(Map<String, dynamic> json) {
    String? message;
    final msg = json['message'];
    if (msg != null) {
      if (msg is List) {
        message = msg.map((e) => e?.toString()).whereType<String>().join(', ');
      } else {
        message = msg.toString();
      }
    }

    return ApiResponseGarageSaleList(
      success: json['success'] ?? false,
      garageSales: json['data'] != null
          ? (json['data'] as List)
              .map((e) => GarageSale.fromJson(e))
              .toList()
          : null,
      message: message,
      errorCode: json['errorCode']?.toString(),
    );
  }
}
