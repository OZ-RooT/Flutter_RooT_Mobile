class ProductResponse {
  final int id;
  final SellerInfo seller;
  final String title;
  final double price;
  final String? description;
  final String? body;
  final int type;
  final int? garageSaleId;
  final List<String> imageUrls;
  final double? sale;
  final DateTime createdAt;
  final String? location;
  final List<String> tags;
  final bool? isFavorite;
  
  ProductResponse({
    required this.id,
    required this.seller,
    required this.title,
    required this.price,
    this.description,
    this.body,
    required this.type,
    this.garageSaleId,
    required this.imageUrls,
    this.sale,
    required this.createdAt,
    this.location,
    this.tags = const [],
    this.isFavorite,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    return ProductResponse(
      id: json['id'],
      seller: SellerInfo.fromJson(json['seller'] ?? {}),
      title: json['title'] ?? '',
      price: json['price'] ?? 0,
      description: json['description'],
      body: json['body'],
      type: json['type'] ?? 0,
      garageSaleId: json['garageSaleId'],
      imageUrls: json['imageUrls'] != null
          ? List<String>.from(json['imageUrls'])
          : [],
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
      location: json['location'],
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    );
  }
}

class SellerInfo {
  final int id;
  final String name;
  final String? profileImageUrl;
  final int? rating;

  SellerInfo({
    required this.id,
    required this.name,
    this.profileImageUrl,
    this.rating,
  });

  factory SellerInfo.fromJson(Map<String, dynamic> json) {
    return SellerInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      profileImageUrl: json['profileImageUrl'],
      rating: json['rating'],
    );
  }
}
