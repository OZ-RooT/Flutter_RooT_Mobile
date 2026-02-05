class CommunityListResponse {
  final int id;
  final String name;
  final String? description;
  final int points;
  final int gradeLevel;
  final int postCount;
  final DateTime createdAt;
  final List<String> tags;

  CommunityListResponse({
    required this.id,
    required this.name,
    this.description,
    required this.points,
    required this.gradeLevel,
    required this.postCount,
    required this.createdAt,
    this.tags = const [],
  });

  factory CommunityListResponse.fromJson(Map<String, dynamic> json) {
    return CommunityListResponse(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'],
      points: json['points'] ?? 0,
      gradeLevel: json['gradeLevel'] ?? 0,
      postCount: json['postCount'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    );
  }
}
