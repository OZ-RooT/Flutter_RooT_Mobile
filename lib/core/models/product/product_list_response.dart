import 'product_response.dart';

class ProductListResponse {
  final int id;
  final String title;
  final double price;
  final String? description;
  final int type;
  final String? thumbnailUrl;
  final double? sale;
  final DateTime createdAt;
  final SellerInfo seller;
  final List<String> tags;

  ProductListResponse({
    required this.id,
    required this.title,
    required this.price,
    this.description,
    required this.type,
    this.thumbnailUrl,
    this.sale,
    required this.createdAt,
    required this.seller,
    this.tags = const [],
  });

  factory ProductListResponse.fromJson(Map<String, dynamic> json) {
    return ProductListResponse(
      id: json['id'],
      title: json['title'] ?? '',
      price: json['price'] != null ? (json['price'] as num).toDouble() : 0,
      description: json['description'],
      type: json['type'] ?? 0,
      thumbnailUrl: json['thumbnailUrl'],
      sale: json['sale'] != null 
          ? (json['sale'] as num).toDouble() 
          : json['salePrice'] != null 
              ? (json['salePrice'] as num).toDouble() 
              : json['sale_price'] != null 
                  ? (json['sale_price'] as num).toDouble() 
                  : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      seller: SellerInfo.fromJson(json['seller'] ?? {}),
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    );
  }

  factory ProductListResponse.fromProductResponse(ProductResponse product) {
    return ProductListResponse(
      id: product.id,
      title: product.title,
      price: product.price,
      description: product.description,
      type: product.type,
      thumbnailUrl: product.imageUrls.isNotEmpty ? product.imageUrls[0] : null,
      sale: product.sale,
      createdAt: product.createdAt,
      seller: product.seller,
      tags: product.tags,
    );
  }

  factory ProductListResponse.fromProduct(ProductResponse product) {
    return ProductListResponse(
      id: product.id,
      title: product.title,
      price: product.price,
      description: product.description,
      type: product.type,
      thumbnailUrl: product.imageUrls.isNotEmpty ? product.imageUrls[0] : null,
      sale: product.sale,
      createdAt: product.createdAt,
      seller: product.seller,
      tags: product.tags,
    );
  }
}
