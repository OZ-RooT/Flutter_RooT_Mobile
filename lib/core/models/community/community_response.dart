class CommunityResponse {
  final int id;
  final OwnerInfo owner;
  final String name;
  final String? description;
  final int points;
  final int gradeLevel;
  final DateTime createdAt;
  final List<String> tags;

  CommunityResponse({
    required this.id,
    required this.owner,
    required this.name,
    this.description,
    required this.points,
    required this.gradeLevel,
    required this.createdAt,
    this.tags = const [],
  });

  factory CommunityResponse.fromJson(Map<String, dynamic> json) {
    return CommunityResponse(
      id: json['id'] ?? 0,
      owner: OwnerInfo.fromJson(json['owner'] ?? {}),
      name: json['name'] ?? '',
      description: json['description'],
      points: json['points'] ?? 0,
      gradeLevel: json['gradeLevel'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
    );
  }
}

class OwnerInfo {
  final int id;
  final String name;

  OwnerInfo({
    required this.id,
    required this.name,
  });

  factory OwnerInfo.fromJson(Map<String, dynamic> json) {
    return OwnerInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}
