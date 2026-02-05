import 'chat_message.dart';
import 'chat_room.dart';

class ChatState {
  final bool isConnected;
  final int? currentChatRoomId;
  final Map<int, List<ChatMessage>> messages;
  final List<ChatRoom> chatRooms;
  final String? error;

  ChatState({
    this.isConnected = false,
    this.currentChatRoomId,
    Map<int, List<ChatMessage>>? messages,
    List<ChatRoom>? chatRooms,
    this.error,
  })  : messages = messages ?? {},
        chatRooms = chatRooms ?? [];

  ChatState copyWith({
    bool? isConnected,
    int? currentChatRoomId,
    Map<int, List<ChatMessage>>? messages,
    List<ChatRoom>? chatRooms,
    String? error,
  }) {
    return ChatState(
      isConnected: isConnected ?? this.isConnected,
      currentChatRoomId: currentChatRoomId ?? this.currentChatRoomId,
      messages: messages ?? this.messages,
      chatRooms: chatRooms ?? this.chatRooms,
      error: error,
    );
  }

  List<ChatMessage> getMessagesForRoom(int chatRoomId) {
    return messages[chatRoomId] ?? [];
  }
}
