class ProductImage {
  final int? productId;
  final int? imageId;
  final String? imageUrl;

  ProductImage({
    this.productId,
    this.imageId,
    this.imageUrl,
  });

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      productId: json['product']?['id'] ?? json['productId'],
      imageId: json['image']?['id'] ?? json['imageId'],
      imageUrl: json['image']?['url'] ?? json['imageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'imageId': imageId,
      'imageUrl': imageUrl,
    };
  }
}
