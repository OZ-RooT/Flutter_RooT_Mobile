import 'package:get/get.dart';
import '../../../core/network/api/chat_repository.dart';
import '../../../core/models/chat/chat_room.dart';

class ChatRoomController extends GetxController {
  final ChatRepository _repo = ChatRepository();

  var chatRooms = <ChatRoom>[].obs;
  var isLoading = false.obs;
  var error = ''.obs;
  var currentFilter = 'all'.obs;

  Future<void> loadChatRooms({String? filter}) async {
    isLoading.value = true;
    error.value = '';
    try {
      final filterValue = filter ?? currentFilter.value;
      currentFilter.value = filterValue;
      final rooms = await _repo.getChatRooms(filter: filterValue);
      chatRooms.value = rooms;
    } catch (e) {
      error.value = '채팅방 목록을 불러오는데 실패했습니다: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAsRead(int chatRoomId) async {
    try {
      await _repo.readChatRoom(chatRoomId);
      final index = chatRooms.indexWhere((r) => r.id == chatRoomId);
      if (index >= 0) {
        final room = chatRooms[index];
        chatRooms[index] = ChatRoom(
          id: room.id,
          productId: room.productId,
          productTitle: room.productTitle,
          sellerId: room.sellerId,
          sellerName: room.sellerName,
          buyerId: room.buyerId,
          buyerName: room.buyerName,
          createdAt: room.createdAt,
          lastMessage: room.lastMessage,
          lastMessageTime: room.lastMessageTime,
          unreadCount: 0,
        );
      }
    } catch (e) {
      print('읽음 처리 실패: $e');
    }
  }

  Future<ChatRoom?> createOrGetChatRoom(int productId) async {
    isLoading.value = true;
    error.value = '';
    try {
      final room = await _repo.createOrGetChatRoom(productId);
      if (room != null) {
        final index = chatRooms.indexWhere((r) => r.id == room.id);
        if (index >= 0) {
          chatRooms[index] = room;
        } else {
          chatRooms.insert(0, room);
        }
      }
      return room;
    } catch (e) {
      error.value = '채팅방을 생성하는데 실패했습니다: ${e.toString()}';
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  void refreshChatRooms() {
    loadChatRooms();
  }

  @override
  void onInit() {
    super.onInit();
    loadChatRooms();
  }
}
