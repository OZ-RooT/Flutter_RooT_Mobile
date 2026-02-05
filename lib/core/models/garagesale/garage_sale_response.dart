import '../product/product_list_response.dart';
import 'garage_sale_list_response.dart';

class GarageSaleResponse {
  final int id;
  final OwnerInfo owner;
  final String name;
  final double latitude;
  final double longitude;
  final DateTime startTime;
  final DateTime endTime;
  final List<ProductListResponse>? products;
  final DateTime createdAt;

  GarageSaleResponse({
    required this.id,
    required this.owner,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.startTime,
    required this.endTime,
    this.products,
    required this.createdAt,
  });

  factory GarageSaleResponse.fromJson(Map<String, dynamic> json) {
    return GarageSaleResponse(
      id: json['id'],
      owner: OwnerInfo.fromJson(json['owner'] ?? {}),
      name: json['name'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'])
          : DateTime.now(),
      products: json['products'] != null
          ? (json['products'] as List)
              .map((e) => ProductListResponse.fromJson(e))
              .toList()
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
