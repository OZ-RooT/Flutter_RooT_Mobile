class GarageSaleListResponse {
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  final DateTime startTime;
  final DateTime endTime;
  final OwnerInfo owner;
  final int productCount;
  final DateTime createdAt;
  final String? location;
  final String? description;
  final List<String> tags;
  final String? imageUrl;
  final List<String> imageUrls;

  GarageSaleListResponse({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.startTime,
    required this.endTime,
    required this.owner,
    required this.productCount,
    required this.createdAt,
    this.location,
    this.description,
    this.tags = const [],
    this.imageUrl,
    this.imageUrls = const [],
  });

  factory GarageSaleListResponse.fromJson(Map<String, dynamic> json) {
    return GarageSaleListResponse(
      id: json['id'],
      name: json['name'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
      startTime: json['startTime'] != null
          ? DateTime.parse(json['startTime'])
          : DateTime.now(),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'])
          : DateTime.now(),
      owner: OwnerInfo.fromJson(json['owner'] ?? {}),
      productCount: json['productCount'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      location: json['location'],
      description: json['description'],
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
      imageUrl: json['imageUrl'],
      imageUrls: json['imageUrls'] != null
          ? List<String>.from(json['imageUrls'])
          : (json['imageUrl'] != null ? [json['imageUrl']] : []),
    );
  }
}

class OwnerInfo {
  final int id;
  final String name;
  final String? profileImageUrl;
  final int? rating;

  OwnerInfo({
    required this.id,
    required this.name,
    this.profileImageUrl,
    this.rating,
  });

  factory OwnerInfo.fromJson(Map<String, dynamic> json) {
    return OwnerInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      profileImageUrl: json['profileImageUrl'],
      rating: json['rating'],
    );
  }
}
