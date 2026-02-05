import 'product_image.dart';

class Product {
  final int id;
  final int sellerId;
  final String sellerName;
  final String? sellerProfileImageUrl;
  final String title;
  final int price;
  final String? description;
  final String? body;
  final int type; // 0 = USED, 1 = GARAGE
  final int? garageSaleId;
  final List<ProductImage> productImages;
  final DateTime createdAt;
  final bool? isFavorite;

  Product({
    required this.id,
    required this.sellerId,
    required this.sellerName,
    this.sellerProfileImageUrl,
    required this.title,
    required this.price,
    this.description,
    this.body,
    required this.type,
    this.garageSaleId,
    required this.productImages,
    required this.createdAt,
    this.isFavorite,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      sellerId: json['seller']?['id'] ?? json['sellerId'] ?? 0,
      sellerName: json['seller']?['name'] ?? json['sellerName'] ?? '',
      sellerProfileImageUrl: json['seller']?['profileImage']?['url'] ?? json['sellerProfileImageUrl'],
      title: json['title'] ?? '',
      price: json['price'] ?? 0,
      description: json['description'],
      body: json['body'],
      type: json['type'] ?? 0,
      garageSaleId: json['garageSale']?['id'] ?? json['garageSaleId'],
      productImages: json['productImages'] != null
          ? (json['productImages'] as List)
              .map((e) => ProductImage.fromJson(e))
              .toList()
          : [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      isFavorite: json['isFavorite'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerProfileImageUrl': sellerProfileImageUrl,
      'title': title,
      'price': price,
      'description': description,
      'body': body,
      'type': type,
      'garageSaleId': garageSaleId,
      'productImages': productImages.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }
}
