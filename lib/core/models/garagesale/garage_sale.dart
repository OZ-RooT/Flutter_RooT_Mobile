import '../product/product.dart';

class GarageSale {
  final int id;
  final int ownerId;
  final String ownerName;
  final String? ownerProfileImageUrl;
  final String name;
  final double latitude;
  final double longitude;
  final DateTime startTime;
  final DateTime endTime;
  final List<Product>? products;
  final DateTime createdAt;
  final bool? isFavorite;

  GarageSale({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    this.ownerProfileImageUrl,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.startTime,
    required this.endTime,
    this.products,
    required this.createdAt,
    this.isFavorite,
  });

  factory GarageSale.fromJson(Map<String, dynamic> json) {
    return GarageSale(
      id: json['id'],
      ownerId: json['owner']?['id'] ?? json['ownerId'] ?? 0,
      ownerName: json['owner']?['name'] ?? json['ownerName'] ?? '',
      ownerProfileImageUrl: json['owner']?['profileImage']?['url'] ?? json['ownerProfileImageUrl'],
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
              .map((e) => Product.fromJson(e))
              .toList()
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      isFavorite: json['isFavorite'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerProfileImageUrl': ownerProfileImageUrl,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'products': products?.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }
}
