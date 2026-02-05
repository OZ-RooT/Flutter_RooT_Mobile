import 'author_info.dart';
import 'reaction_count.dart';

class CommunityCommentListResponse {
  final int id;
  final int postId;
  final AuthorInfo author;
  final int? parentId;
  final String message;
  final ReactionCount reactionCount;
  final int replyCount;
  final DateTime createdAt;

  CommunityCommentListResponse({
    required this.id,
    required this.postId,
    required this.author,
    this.parentId,
    required this.message,
    required this.reactionCount,
    required this.replyCount,
    required this.createdAt,
  });

  factory CommunityCommentListResponse.fromJson(Map<String, dynamic> json) {
    return CommunityCommentListResponse(
      id: json['id'] ?? 0,
      postId: json['postId'] ?? 0,
      author: AuthorInfo.fromJson(json['author'] ?? {}),
      parentId: json['parentId'],
      message: json['message'] ?? '',
      reactionCount: ReactionCount.fromJson(json['reactionCount'] ?? {}),
      replyCount: json['replyCount'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
