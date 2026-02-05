class AuthorInfo {
  final int id;
  final String name;
  final String? profileImageUrl;
  final int? rating;

  AuthorInfo({
    required this.id,
    required this.name,
    this.profileImageUrl,
    this.rating,
  });

  factory AuthorInfo.fromJson(Map<String, dynamic> json) {
    return AuthorInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      profileImageUrl: json['profileImageUrl'],
      rating: json['rating'],
    );
  }
}
