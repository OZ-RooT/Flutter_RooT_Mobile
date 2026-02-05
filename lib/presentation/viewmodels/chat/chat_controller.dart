import 'dart:async';
import 'package:get/get.dart';
import '../../../core/network/api/chat_repository.dart';
import '../../../core/models/chat/chat_message.dart';
import '../../../core/network/service/chat_websocket_service.dart';
import 'chat_room_controller.dart';

class ChatController extends GetxController {
  final ChatRepository _repo = ChatRepository();
  final ChatWebSocketService _wsService = ChatWebSocketService();
  ChatRoomController? _roomController;

  var messages = <ChatMessage>[].obs;
  var isLoading = false.obs;
  var isLoadingMore = false.obs;
  var isSending = false.obs;
  var error = ''.obs;
  var isConnected = false.obs;
  var currentPage = 1;
  var hasMore = true;
  var currentChatRoomId = Rxn<int>();
  var currentUserId = Rxn<int>();

  StreamSubscription<ChatMessage>? _messageSubscription;

  @override
  void onInit() {
    super.onInit();
    _connectWebSocket();
  }

  @override
  void onClose() {
    _messageSubscription?.cancel();
    if (currentChatRoomId.value != null) {
      _wsService.unsubscribeFromChatRoom(currentChatRoomId.value!);
    }
    super.onClose();
  }

  Future<void> _connectWebSocket() async {
    try {
      final connected = await _wsService.connect();
      isConnected.value = connected;
      
      if (!connected) {
        _reconnectWithBackoff();
      }
    } catch (e) {
      print('WebSocket 연결 에러: $e');
      isConnected.value = false;
    }
  }

  Future<void> _reconnectWithBackoff() async {
    int attempts = 0;
    const maxAttempts = 5;
    
    while (attempts < maxAttempts && !isConnected.value) {
      await Future.delayed(Duration(seconds: 2 * (attempts + 1)));
      final connected = await _wsService.reconnect();
      isConnected.value = connected;
      if (connected) break;
      attempts++;
    }
  }

  Future<void> enterChatRoom(int chatRoomId, int userId, {ChatRoomController? roomController}) async {
    _roomController = roomController;

    if (currentChatRoomId.value != null && currentChatRoomId.value != chatRoomId) {
      _wsService.unsubscribeFromChatRoom(currentChatRoomId.value!);
      _messageSubscription?.cancel();
    }

    currentChatRoomId.value = chatRoomId;
    currentUserId.value = userId;
    messages.clear();
    currentPage = 1;
    hasMore = true;

    _connectWebSocket();

    await _repo.readChatRoom(chatRoomId);
    if (_roomController != null) {
      _roomController!.markAsRead(chatRoomId);
    }

    await loadMessages();

    Future.delayed(Duration(milliseconds: 500), () {
      if (_wsService.isConnected) {
        _wsService.subscribeToChatRoom(chatRoomId, userId);
        _listenToMessages();
      }
    });
  }

  void _listenToMessages() {
    if (currentChatRoomId.value == null) return;

    _messageSubscription?.cancel();
    _messageSubscription = _wsService.subscribeToMessages(currentChatRoomId.value!)?.listen(
      (message) {
        if (messages.any((m) => m.id == message.id && m.id != null)) {
          return;
        }

        messages.add(message);
        _sortMessages();

        if (currentChatRoomId.value == message.chatRoomId) {
          _repo.readChatRoom(message.chatRoomId);
          if (_roomController != null) {
            _roomController!.markAsRead(message.chatRoomId);
          }
        }
      },
      onError: (error) {
        print('메시지 수신 에러: $error');
      },
    );
  }

  Future<void> loadMessages({bool loadMore = false}) async {
    if (currentChatRoomId.value == null || currentUserId.value == null) return;

    if (loadMore) {
      if (!hasMore || isLoadingMore.value) return;
      isLoadingMore.value = true;
      currentPage++;
    } else {
      if (isLoading.value) return;
      isLoading.value = true;
      currentPage = 1;
      hasMore = true;
    }

    error.value = '';

    try {
      final pageData = await _repo.getChatMessages(
        currentChatRoomId.value!,
        page: currentPage,
        size: 50,
        currentUserId: currentUserId.value,
      );

      if (pageData != null) {
        if (loadMore) {
          messages.insertAll(0, pageData.content.reversed);
        } else {
          messages.value = pageData.content.reversed.toList();
          if (currentPage == 1 && _roomController != null) {
            _roomController!.markAsRead(currentChatRoomId.value!);
          }
        }

        hasMore = !pageData.last;
        _sortMessages();
      }
    } catch (e) {
      error.value = '메시지를 불러오는데 실패했습니다: ${e.toString()}';
      if (loadMore) {
        currentPage--;
      }
    } finally {
      if (loadMore) {
        isLoadingMore.value = false;
      } else {
        isLoading.value = false;
      }
    }
  }

  void _sortMessages() {
    messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<bool> sendMessage(String text) async {
    if (currentChatRoomId.value == null || currentUserId.value == null) {
      return false;
    }

    if (text.trim().isEmpty) return false;

    isSending.value = true;
    error.value = '';

    final tempMessage = ChatMessage(
      id: null,
      chatRoomId: currentChatRoomId.value!,
      senderId: currentUserId.value!,
      senderName: '',
      message: text.trim(),
      createdAt: DateTime.now(),
      isSent: false,
      isMine: true,
    );

    messages.add(tempMessage);
    _sortMessages();

    try {
      final success = await _wsService.sendMessage(currentChatRoomId.value!, text.trim());

      if (success) {
        final index = messages.indexWhere((m) => m.id == null && m.message == text.trim());
        if (index >= 0) {
          messages[index] = tempMessage.copyWith(isSent: true);
        }
      } else {
        final index = messages.indexWhere((m) => m.id == null && m.message == text.trim());
        if (index >= 0) {
          messages.removeAt(index);
        }
        error.value = '메시지 전송에 실패했습니다';
      }

      return success;
    } catch (e) {
      final index = messages.indexWhere((m) => m.id == null && m.message == text.trim());
      if (index >= 0) {
        messages.removeAt(index);
      }
      error.value = '메시지 전송에 실패했습니다: ${e.toString()}';
      return false;
    } finally {
      isSending.value = false;
    }
  }

  void leaveChatRoom() {
    if (currentChatRoomId.value != null) {
      _wsService.unsubscribeFromChatRoom(currentChatRoomId.value!);
      _messageSubscription?.cancel();
    }
    currentChatRoomId.value = null;
    messages.clear();
    currentPage = 1;
    hasMore = true;
  }
}
