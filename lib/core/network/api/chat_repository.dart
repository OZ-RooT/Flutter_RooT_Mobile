import 'chat_api.dart';
import '../../models/chat/chat_room.dart';
import '../../models/chat/api_response_chat_message_page.dart';

class ChatRepository {
  final ChatApi _api = ChatApi();

  Future<ChatRoom?> createOrGetChatRoom(int productId) async {
    final res = await _api.createOrGetChatRoom(productId);
    if (res.success && res.data != null) {
      return res.data;
    }
    return null;
  }

  Future<List<ChatRoom>> getChatRooms({String? filter}) async {
    final res = await _api.getChatRooms(filter: filter);
    if (res.success && res.data != null) {
      return res.data!;
    }
    return [];
  }

  Future<bool> readChatRoom(int chatRoomId) async {
    return await _api.readChatRoom(chatRoomId);
  }

  Future<PageChatMessage?> getChatMessages(
    int chatRoomId, {
    int page = 1,
    int size = 50,
    int? currentUserId,
  }) async {
    final res = await _api.getChatMessages(
      chatRoomId,
      page: page,
      size: size,
      currentUserId: currentUserId,
    );
    if (res.success && res.data != null) {
      return res.data;
    }
    return null;
  }
}
