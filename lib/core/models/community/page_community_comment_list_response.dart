import 'community_comment_list_response.dart';

class PageCommunityCommentListResponse {
  final int totalPages;
  final int totalElements;
  final int size;
  final List<CommunityCommentListResponse> content;
  final int number;
  final bool first;
  final int numberOfElements;
  final bool last;
  final bool empty;

  PageCommunityCommentListResponse({
    required this.totalPages,
    required this.totalElements,
    required this.size,
    required this.content,
    required this.number,
    required this.first,
    required this.numberOfElements,
    required this.last,
    required this.empty,
  });

  factory PageCommunityCommentListResponse.fromJson(Map<String, dynamic> json) {
    return PageCommunityCommentListResponse(
      totalPages: json['totalPages'] ?? 1,
      totalElements: json['totalElements'] ?? 0,
      size: json['size'] ?? 20,
      content: json['content'] != null
          ? (json['content'] as List)
              .map((e) => CommunityCommentListResponse.fromJson(e))
              .toList()
          : [],
      number: json['number'] ?? 0,
      first: json['first'] ?? true,
      numberOfElements: json['numberOfElements'] ?? 0,
      last: json['last'] ?? true,
      empty: json['empty'] ?? false,
    );
  }
}
