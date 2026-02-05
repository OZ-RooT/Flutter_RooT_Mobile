import 'author_info.dart';
import 'reaction_count.dart';

class CommunityCommentResponse {
  final int id;
  final int postId;
  final AuthorInfo author;
  final int? parentId;
  final String message;
  final ReactionCount reactionCount;
  final List<CommunityCommentResponse> replies;
  final DateTime createdAt;

  CommunityCommentResponse({
    required this.id,
    required this.postId,
    required this.author,
    this.parentId,
    required this.message,
    required this.reactionCount,
    required this.replies,
    required this.createdAt,
  });

  factory CommunityCommentResponse.fromJson(Map<String, dynamic> json) {
    return CommunityCommentResponse(
      id: json['id'] ?? 0,
      postId: json['postId'] ?? 0,
      author: AuthorInfo.fromJson(json['author'] ?? {}),
      parentId: json['parentId'],
      message: json['message'] ?? '',
      reactionCount: ReactionCount.fromJson(json['reactionCount'] ?? {}),
      replies: json['replies'] != null
          ? (json['replies'] as List)
              .map((e) => CommunityCommentResponse.fromJson(e))
              .toList()
          : [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
