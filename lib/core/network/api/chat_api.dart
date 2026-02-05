import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_interceptor.dart';
import 'token_storage.dart';
import '../../models/chat/api_response_chat_room.dart';
import '../../models/chat/api_response_chat_room_list.dart';
import '../../models/chat/api_response_chat_message_page.dart';
import '../../models/chat/chat_room.dart';
import '../../data/dummy_data.dart';

class ChatApi {
  static String get _baseUrl => dotenv.env['BASE_URL'] ?? '';
  static bool get _isDummyMode => dotenv.env['DUMMY_MODE']?.toLowerCase() == 'true';
  final AuthClient _client = AuthClient(http.Client());

  Future<ApiResponseChatRoom> createOrGetChatRoom(int productId) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      final dummyData = DummyData.getDummyChatRoom(productId);
      return ApiResponseChatRoom(
        success: true,
        data: ChatRoom.fromJson(dummyData),
      );
    }

    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }

    final uri = Uri.parse('$_baseUrl/api/v1/chat/rooms').replace(
      queryParameters: {'productId': productId.toString()},
    );

    final response = await _client.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    return ApiResponseChatRoom.fromJson(jsonDecode(response.body));
  }

  Future<ApiResponseChatRoomList> getChatRooms({String? filter}) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      final dummyRooms = DummyData.getDummyChatRooms();
      return ApiResponseChatRoomList(
        success: true,
        data: dummyRooms.map((r) => ChatRoom.fromJson(r)).toList(),
      );
    }

    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }

    final queryParams = <String, String>{};
    if (filter != null && filter.isNotEmpty) {
      queryParams['filter'] = filter;
    }

    final uri = Uri.parse('$_baseUrl/api/v1/chat/rooms').replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final responseBody = jsonDecode(response.body);
    
    if (responseBody is List) {
      final rooms = responseBody.map((e) => ChatRoom.fromJson(e)).toList();
      return ApiResponseChatRoomList(
        success: true,
        data: rooms,
      );
    }
    
    return ApiResponseChatRoomList.fromJson(responseBody);
  }

  Future<bool> readChatRoom(int chatRoomId) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 300));
      return true;
    }

    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }

    final response = await _client.post(
      Uri.parse('$_baseUrl/api/v1/chat/rooms/$chatRoomId/read'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    return response.statusCode >= 200 && response.statusCode < 300;
  }

  Future<ApiResponseChatMessagePage> getChatMessages(
    int chatRoomId, {
    int page = 1,
    int size = 50,
    int? currentUserId,
  }) async {
    if (_isDummyMode) {
      await Future.delayed(Duration(milliseconds: 500));
      final dummyData = DummyData.getDummyChatMessagePage(chatRoomId);
      return ApiResponseChatMessagePage.fromJson(
        {'success': true, 'data': dummyData},
        currentUserId: currentUserId ?? 2,
      );
    }

    final token = TokenStorage.accessToken;
    if (token == null) {
      throw Exception('인증이 필요합니다');
    }

    final uri = Uri.parse('$_baseUrl/api/v1/chat/rooms/$chatRoomId/messages').replace(
      queryParameters: {
        'page': page.toString(),
        'size': size.toString(),
      },
    );

    final response = await _client.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    return ApiResponseChatMessagePage.fromJson(
      jsonDecode(response.body),
      currentUserId: currentUserId,
    );
  }

}
