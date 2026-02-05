import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_interceptor.dart';
import 'token_storage.dart';
import '../../models/community/api_response_community_response.dart';
import '../../models/community/api_response_community_post_response.dart';
import '../../models/community/api_response_community_comment_response.dart';
import '../../models/community/api_response_page_community_list_response.dart';
import '../../models/community/api_response_page_community_post_list_response.dart';
import '../../models/community/api_response_page_community_comment_list_response.dart';
import '../../models/community/api_response_list_community_comment_response.dart';
import '../../data/dummy_data.dart';

class CommunityApi {
  static String get _baseUrl => dotenv.env['BASE_URL'] ?? '';
  static bool get _isDummyMode => dotenv.env['DUMMY_MODE']?.toLowerCase() == 'true';
  final AuthClient _client = AuthClient(http.Client());

  Future<ApiResponsePageCommunityListResponse> getCommunities({
    int? page,
    int? limit,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponsePageCommunityListResponse(
        success: true,
        pageData: DummyData.getDummyPageCommunityList(page: page ?? 1, limit: limit ?? 20),
      );
    }

    final token = TokenStorage.accessToken;
    final queryParams = <String, String>{};
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();
    final uri = Uri.parse('$_baseUrl/api/v1/communities').replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponsePageCommunityListResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseCommunityResponse> getCommunityById(int id) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponseCommunityResponse(
        success: true,
        community: DummyData.getDummyCommunityResponse(id),
      );
    }

    final token = TokenStorage.accessToken;
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/v1/communities/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponseCommunityResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseCommunityResponse> createCommunity(Map<String, dynamic> body) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/communities'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return ApiResponseCommunityResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseCommunityResponse> updateCommunity(int id, Map<String, dynamic> body) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.put(
      Uri.parse('$_baseUrl/api/v1/communities/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return ApiResponseCommunityResponse.fromJson(jsonDecode(response.body));
  }

  Future<bool> deleteCommunity(int id) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.delete(
      Uri.parse('$_baseUrl/api/v1/communities/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  Future<ApiResponsePageCommunityPostListResponse> getPosts({
    required int channelId,
    int? page,
    int? limit,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponsePageCommunityPostListResponse(
        success: true,
        pageData: DummyData.getDummyPageCommunityPostList(channelId: channelId, page: page ?? 1, limit: limit ?? 20),
      );
    }

    final token = TokenStorage.accessToken;
    final queryParams = <String, String>{'channelId': channelId.toString()};
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();
    final uri = Uri.parse('$_baseUrl/api/v1/community/posts').replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponsePageCommunityPostListResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseCommunityPostResponse> getPostById(int id) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponseCommunityPostResponse(
        success: true,
        post: DummyData.getDummyCommunityPostResponse(id),
      );
    }

    final token = TokenStorage.accessToken;
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/v1/community/posts/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponseCommunityPostResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseCommunityPostResponse> createPost(Map<String, dynamic> body) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/community/posts'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return ApiResponseCommunityPostResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseCommunityPostResponse> updatePost(int id, Map<String, dynamic> body) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.put(
      Uri.parse('$_baseUrl/api/v1/community/posts/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return ApiResponseCommunityPostResponse.fromJson(jsonDecode(response.body));
  }

  Future<bool> deletePost(int id) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.delete(
      Uri.parse('$_baseUrl/api/v1/community/posts/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  Future<bool> reactToPost(int id, Map<String, dynamic> body) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 300));
      return true;
    }

    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/community/posts/$id/reactions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  Future<ApiResponsePageCommunityCommentListResponse> getComments({
    required int postId,
    int? page,
    int? limit,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponsePageCommunityCommentListResponse(
        success: true,
        pageData: DummyData.getDummyPageCommunityCommentList(postId: postId, page: page ?? 1, limit: limit ?? 20),
      );
    }

    final token = TokenStorage.accessToken;
    final queryParams = <String, String>{'postId': postId.toString()};
    if (page != null) queryParams['page'] = page.toString();
    if (limit != null) queryParams['limit'] = limit.toString();
    final uri = Uri.parse('$_baseUrl/api/v1/community/comments').replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponsePageCommunityCommentListResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseListCommunityCommentResponse> getCommentsWithReplies({
    required int postId,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponseListCommunityCommentResponse(
        success: true,
        comments: DummyData.getDummyCommunityCommentsWithReplies(postId),
      );
    }

    final token = TokenStorage.accessToken;
    final uri = Uri.parse('$_baseUrl/api/v1/community/comments/tree').replace(queryParameters: {'postId': postId.toString()});
    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponseListCommunityCommentResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseCommunityCommentResponse> getCommentById(int id) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      return ApiResponseCommunityCommentResponse(
        success: true,
        comment: DummyData.getDummyCommunityCommentResponse(id),
      );
    }

    final token = TokenStorage.accessToken;
    final response = await _client.get(
      Uri.parse('$_baseUrl/api/v1/community/comments/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return ApiResponseCommunityCommentResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseCommunityCommentResponse> createComment(Map<String, dynamic> body) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/community/comments'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return ApiResponseCommunityCommentResponse.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseCommunityCommentResponse> updateComment(int id, Map<String, dynamic> body) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.put(
      Uri.parse('$_baseUrl/api/v1/community/comments/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return ApiResponseCommunityCommentResponse.fromJson(jsonDecode(response.body));
  }

  Future<bool> deleteComment(int id) async {
    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.delete(
      Uri.parse('$_baseUrl/api/v1/community/comments/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  Future<bool> reactToComment(int id, Map<String, dynamic> body) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 300));
      return true;
    }

    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }
    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/community/comments/$id/reactions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    return response.statusCode >= 200 && response.statusCode < 300;
  }

}
