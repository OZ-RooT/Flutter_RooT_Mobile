import 'package:get/get.dart';
import '../../../core/network/api/community_repository.dart';
import '../../../core/models/community/community_response.dart';
import '../../../core/models/community/community_list_response.dart';
import '../../../core/models/community/community_post_response.dart';
import '../../../core/models/community/community_post_list_response.dart';
import '../../../core/models/community/community_comment_response.dart';
import '../../../core/data/dummy_data.dart';

class CommunityController extends GetxController {
  final CommunityRepository _repo = CommunityRepository();

  var isLoadingCommunities = false.obs;
  var isLoadingPosts = false.obs;
  var isLoadingComments = false.obs;
  var isLoadingCommunityDetail = false.obs;

  var communities = <CommunityListResponse>[].obs;
  var myCommunities = <CommunityListResponse>[].obs;
  var recommendedCommunities = <CommunityListResponse>[].obs;
  var communityDetail = Rxn<CommunityResponse>();
  var posts = <CommunityPostListResponse>[].obs;
  var postDetail = Rxn<CommunityPostResponse>();
  var comments = <CommunityCommentResponse>[].obs;

  var currentCommunityPage = 1.obs;
  var currentPostPage = 1.obs;
  var hasMoreCommunities = true.obs;
  var hasMorePosts = true.obs;
  var selectedCategory = Rxn<String>();

  Future<void> loadCommunities({int? page}) async {
    if (isLoadingCommunities.value) return;
    
    isLoadingCommunities.value = true;
    try {
      final pageNum = page ?? currentCommunityPage.value;
      final result = await _repo.getCommunities(page: pageNum, limit: 20);
      if (result != null && result.content.isNotEmpty) {
        if (pageNum == 1) {
          communities.value = result.content;
        } else {
          communities.addAll(result.content);
        }
        currentCommunityPage.value = result.number + 1;
        hasMoreCommunities.value = !result.last;
      } else {
        if (pageNum == 1) {
          communities.value = DummyData.getDummyCommunities();
        }
      }
    } catch (e) {
      print('Error loading communities: $e');
      if (page == null || page == 1) {
        communities.value = DummyData.getDummyCommunities();
      }
    } finally {
      isLoadingCommunities.value = false;
    }
  }


  Future<void> loadMyCommunities() async {
    try {
      final result = await _repo.getCommunities(page: 1, limit: 10);
      if (result != null && result.content.isNotEmpty) {
        myCommunities.value = result.content.take(5).toList();
      } else {
        final dummy = DummyData.getDummyCommunities();
        myCommunities.value = dummy.take(2).toList();
      }
    } catch (e) {
      print('Error loading my communities: $e');
      final dummy = DummyData.getDummyCommunities();
      myCommunities.value = dummy.take(2).toList();
    }
  }

  Future<void> loadRecommendedCommunities() async {
    try {
      final result = await _repo.getCommunities(page: 2, limit: 10);
      if (result != null && result.content.isNotEmpty) {
        recommendedCommunities.value = result.content.take(5).toList();
      } else {
        final dummy = DummyData.getDummyCommunities();
        recommendedCommunities.value = dummy.skip(2).take(3).toList();
      }
    } catch (e) {
      print('Error loading recommended communities: $e');
      final dummy = DummyData.getDummyCommunities();
      recommendedCommunities.value = dummy.skip(2).take(3).toList();
    }
  }

  Future<void> loadCommunityDetail(int id) async {
    isLoadingCommunityDetail.value = true;
    try {
      final result = await _repo.getCommunityById(id);
      if (result != null) {
        communityDetail.value = result;
      } else {
        communityDetail.value = DummyData.getDummyCommunityDetail(id);
      }
    } catch (e) {
      print('Error loading community detail: $e');
      communityDetail.value = DummyData.getDummyCommunityDetail(id);
    } finally {
      isLoadingCommunityDetail.value = false;
    }
  }


  Future<void> loadPosts({
    required int channelId,
    int? page,
    bool refresh = false,
  }) async {
    if (isLoadingPosts.value && !refresh) return;
    
    isLoadingPosts.value = true;
    try {
      final pageNum = page ?? (refresh ? 1 : currentPostPage.value);
      final result = await _repo.getPosts(
        channelId: channelId,
        page: pageNum,
        limit: 20,
      );
      if (result != null && result.content.isNotEmpty) {
        if (refresh || pageNum == 1) {
          posts.value = result.content;
        } else {
          posts.addAll(result.content);
        }
        currentPostPage.value = result.number + 1;
        hasMorePosts.value = !result.last;
      } else {
        if (refresh || pageNum == 1) {
          posts.value = DummyData.getDummyPosts(channelId);
        }
      }
    } catch (e) {
      print('Error loading posts: $e');
      if (refresh || page == null || page == 1) {
        posts.value = DummyData.getDummyPosts(channelId);
      }
    } finally {
      isLoadingPosts.value = false;
    }
  }


  Future<void> loadPostDetail(int id) async {
    try {
      final result = await _repo.getPostById(id);
      if (result != null) {
        postDetail.value = result;
      } else {
        postDetail.value = DummyData.getDummyPostDetail(id);
      }
    } catch (e) {
      print('Error loading post detail: $e');
      postDetail.value = DummyData.getDummyPostDetail(id);
    }
  }


  Future<void> loadComments({
    required int postId,
    bool withReplies = false,
  }) async {
    isLoadingComments.value = true;
    try {
      if (withReplies) {
        final result = await _repo.getCommentsWithReplies(postId: postId);
        if (result != null && result.isNotEmpty) {
          comments.value = result;
        } else {
          comments.value = DummyData.getDummyCommentsWithReplies(postId);
        }
      } else {
        final result = await _repo.getComments(postId: postId, page: 1, limit: 20);
        if (result != null && result.content.isNotEmpty) {
          comments.value = result.content
              .map((c) => CommunityCommentResponse(
                    id: c.id,
                    postId: c.postId,
                    author: c.author,
                    parentId: c.parentId,
                    message: c.message,
                    reactionCount: c.reactionCount,
                    replies: [],
                    createdAt: c.createdAt,
                  ))
              .toList();
        } else {
          comments.value = DummyData.getDummyCommentsWithReplies(postId);
        }
      }
    } catch (e) {
      print('Error loading comments: $e');
      comments.value = DummyData.getDummyCommentsWithReplies(postId);
    } finally {
      isLoadingComments.value = false;
    }
  }


  Future<bool> joinCommunity(int id) async {
    try {
      final result = await _repo.createCommunity({'name': 'Joined Community'});
      if (result != null) {
        await loadMyCommunities();
        return true;
      }
      return false;
    } catch (e) {
      print('Error joining community: $e');
      return false;
    }
  }

  Future<CommunityResponse?> createCommunity(Map<String, dynamic> body) async {
    try {
      return await _repo.createCommunity(body);
    } catch (e) {
      print('Error creating community: $e');
      return null;
    }
  }

  Future<bool> reactToPost(int postId, int reaction) async {
    try {
      return await _repo.reactToPost(postId, {'reaction': reaction});
    } catch (e) {
      print('Error reacting to post: $e');
      return false;
    }
  }

  Future<bool> reactToComment(int commentId, int reaction) async {
    try {
      return await _repo.reactToComment(commentId, {'reaction': reaction});
    } catch (e) {
      print('Error reacting to comment: $e');
      return false;
    }
  }

  Future<CommunityPostResponse?> createPost({
    required int channelId,
    required String title,
    String? body,
    List<int>? imageIds,
  }) async {
    try {
      final bodyData = <String, dynamic>{
        'channelId': channelId,
        'title': title,
      };
      if (body != null) bodyData['body'] = body;
      if (imageIds != null) bodyData['imageIds'] = imageIds;
      
      return await _repo.createPost(bodyData);
    } catch (e) {
      print('Error creating post: $e');
      return null;
    }
  }

  Future<CommunityCommentResponse?> createComment({
    required int postId,
    required String message,
    int? parentId,
  }) async {
    try {
      final bodyData = <String, dynamic>{
        'postId': postId,
        'message': message,
      };
      if (parentId != null) bodyData['parentId'] = parentId;
      
      return await _repo.createComment(bodyData);
    } catch (e) {
      print('Error creating comment: $e');
      return null;
    }
  }

  void selectCategory(String? category) {
    selectedCategory.value = category;
  }

  List<CommunityListResponse> getFilteredMyCommunities() {
    if (selectedCategory.value == null) {
      return myCommunities;
    }
    return myCommunities
        .where((community) =>
            community.name.toLowerCase().contains(selectedCategory.value!.toLowerCase()))
        .toList();
  }

  List<CommunityListResponse> getFilteredRecommendedCommunities() {
    if (selectedCategory.value == null) {
      return recommendedCommunities;
    }
    return recommendedCommunities
        .where((community) =>
            community.name.toLowerCase().contains(selectedCategory.value!.toLowerCase()))
        .toList();
  }

  List<CommunityPostListResponse> getFilteredPosts() {
    if (selectedCategory.value == null) {
      return posts;
    }
    return posts
        .where((post) =>
            post.channelName.toLowerCase().contains(selectedCategory.value!.toLowerCase()))
        .toList();
  }
}
