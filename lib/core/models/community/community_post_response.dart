import 'author_info.dart';
import 'reaction_count.dart';

class CommunityPostResponse {
  final int id;
  final int channelId;
  final String channelName;
  final AuthorInfo author;
  final String title;
  final String? body;
  final List<String> imageUrls;
  final ReactionCount reactionCount;
  final int commentCount;
  final DateTime createdAt;

  CommunityPostResponse({
    required this.id,
    required this.channelId,
    required this.channelName,
    required this.author,
    required this.title,
    this.body,
    required this.imageUrls,
    required this.reactionCount,
    required this.commentCount,
    required this.createdAt,
  });

  factory CommunityPostResponse.fromJson(Map<String, dynamic> json) {
    return CommunityPostResponse(
      id: json['id'] ?? 0,
      channelId: json['channelId'] ?? 0,
      channelName: json['channelName'] ?? '',
      author: AuthorInfo.fromJson(json['author'] ?? {}),
      title: json['title'] ?? '',
      body: json['body'],
      imageUrls: json['imageUrls'] != null
          ? List<String>.from(json['imageUrls'])
          : [],
      reactionCount: ReactionCount.fromJson(json['reactionCount'] ?? {}),
      commentCount: json['commentCount'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
