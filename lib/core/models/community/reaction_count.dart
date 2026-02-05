class ReactionCount {
  final int likeCount;
  final int dislikeCount;

  ReactionCount({
    required this.likeCount,
    required this.dislikeCount,
  });

  factory ReactionCount.fromJson(Map<String, dynamic> json) {
    return ReactionCount(
      likeCount: json['likeCount'] ?? 0,
      dislikeCount: json['dislikeCount'] ?? 0,
    );
  }
}
