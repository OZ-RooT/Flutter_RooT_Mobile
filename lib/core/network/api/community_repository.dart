import 'community_api.dart';
import '../../models/community/community_response.dart';
import '../../models/community/community_post_response.dart';
import '../../models/community/community_comment_response.dart';
import '../../models/community/page_community_list_response.dart';
import '../../models/community/page_community_post_list_response.dart';
import '../../models/community/page_community_comment_list_response.dart';

class CommunityRepository {
  final CommunityApi _api = CommunityApi();

  Future<PageCommunityListResponse?> getCommunities({
    int? page,
    int? limit,
  }) async {
    final res = await _api.getCommunities(page: page, limit: limit);
    if (res.success && res.pageData != null) {
      return res.pageData;
    }
    return null;
  }

  Future<CommunityResponse?> getCommunityById(int id) async {
    final res = await _api.getCommunityById(id);
    if (res.success && res.community != null) {
      return res.community;
    }
    return null;
  }

  Future<CommunityResponse?> createCommunity(Map<String, dynamic> body) async {
    final res = await _api.createCommunity(body);
    if (res.success && res.community != null) {
      return res.community;
    }
    return null;
  }

  Future<CommunityResponse?> updateCommunity(int id, Map<String, dynamic> body) async {
    final res = await _api.updateCommunity(id, body);
    if (res.success && res.community != null) {
      return res.community;
    }
    return null;
  }

  Future<bool> deleteCommunity(int id) async {
    return await _api.deleteCommunity(id);
  }

  Future<PageCommunityPostListResponse?> getPosts({
    required int channelId,
    int? page,
    int? limit,
  }) async {
    final res = await _api.getPosts(channelId: channelId, page: page, limit: limit);
    if (res.success && res.pageData != null) {
      return res.pageData;
    }
    return null;
  }

  Future<CommunityPostResponse?> getPostById(int id) async {
    final res = await _api.getPostById(id);
    if (res.success && res.post != null) {
      return res.post;
    }
    return null;
  }

  Future<CommunityPostResponse?> createPost(Map<String, dynamic> body) async {
    final res = await _api.createPost(body);
    if (res.success && res.post != null) {
      return res.post;
    }
    return null;
  }

  Future<CommunityPostResponse?> updatePost(int id, Map<String, dynamic> body) async {
    final res = await _api.updatePost(id, body);
    if (res.success && res.post != null) {
      return res.post;
    }
    return null;
  }

  Future<bool> deletePost(int id) async {
    return await _api.deletePost(id);
  }

  Future<bool> reactToPost(int id, Map<String, dynamic> body) async {
    return await _api.reactToPost(id, body);
  }

  Future<PageCommunityCommentListResponse?> getComments({
    required int postId,
    int? page,
    int? limit,
  }) async {
    final res = await _api.getComments(postId: postId, page: page, limit: limit);
    if (res.success && res.pageData != null) {
      return res.pageData;
    }
    return null;
  }

  Future<List<CommunityCommentResponse>?> getCommentsWithReplies({
    required int postId,
  }) async {
    final res = await _api.getCommentsWithReplies(postId: postId);
    if (res.success && res.comments != null) {
      return res.comments;
    }
    return null;
  }

  Future<CommunityCommentResponse?> getCommentById(int id) async {
    final res = await _api.getCommentById(id);
    if (res.success && res.comment != null) {
      return res.comment;
    }
    return null;
  }

  Future<CommunityCommentResponse?> createComment(Map<String, dynamic> body) async {
    final res = await _api.createComment(body);
    if (res.success && res.comment != null) {
      return res.comment;
    }
    return null;
  }

  Future<CommunityCommentResponse?> updateComment(int id, Map<String, dynamic> body) async {
    final res = await _api.updateComment(id, body);
    if (res.success && res.comment != null) {
      return res.comment;
    }
    return null;
  }

  Future<bool> deleteComment(int id) async {
    return await _api.deleteComment(id);
  }

  Future<bool> reactToComment(int id, Map<String, dynamic> body) async {
    return await _api.reactToComment(id, body);
  }
}
