import 'author_info.dart';
import 'reaction_count.dart';

class CommunityPostListResponse {
  final int id;
  final int channelId;
  final String channelName;
  final String title;
  final String? body;
  final String? thumbnailUrl;
  final AuthorInfo author;
  final ReactionCount reactionCount;
  final int commentCount;
  final DateTime createdAt;

  CommunityPostListResponse({
    required this.id,
    required this.channelId,
    required this.channelName,
    required this.title,
    this.body,
    this.thumbnailUrl,
    required this.author,
    required this.reactionCount,
    required this.commentCount,
    required this.createdAt,
  });

  factory CommunityPostListResponse.fromJson(Map<String, dynamic> json) {
    return CommunityPostListResponse(
      id: json['id'] ?? 0,
      channelId: json['channelId'] ?? 0,
      channelName: json['channelName'] ?? '',
      title: json['title'] ?? '',
      body: json['body'],
      thumbnailUrl: json['thumbnailUrl'],
      author: AuthorInfo.fromJson(json['author'] ?? {}),
      reactionCount: ReactionCount.fromJson(json['reactionCount'] ?? {}),
      commentCount: json['commentCount'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
