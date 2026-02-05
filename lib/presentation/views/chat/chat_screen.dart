import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:root_mobile/presentation/viewmodels/chat/chat_room_controller.dart';
import '../../../core/models/chat/chat_room.dart';
import '../../../core/network/api/auth_repository.dart';
import '../../../core/models/auth/user_response.dart';
import '../../viewmodels/chat/chat_controller.dart';
import '../../widgets/chat/message_bubble.dart';
import '../../widgets/chat/message_input.dart';
import '../../../shared/styles/colors.dart';

class ChatScreen extends StatefulWidget {
  final ChatRoom chatRoom;
  final int currentUserId;

  const ChatScreen({
    super.key,
    required this.chatRoom,
    required this.currentUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final ChatController _chatController;
  bool _isLoadingMore = false;
  final AuthRepository _authRepository = AuthRepository();
  UserResponse? _partnerUser;

  @override
  void initState() {
    super.initState();
    _chatController = Get.put(ChatController(), tag: widget.chatRoom.id.toString());
    final roomController = Get.find<ChatRoomController>();
    _chatController.enterChatRoom(widget.chatRoom.id, widget.currentUserId, roomController: roomController);

    final otherUserId = widget.chatRoom.getOtherUserId(widget.currentUserId);
    _loadPartnerUser(otherUserId);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        _loadMoreMessages();
      }
    });
  }

  Future<void> _loadPartnerUser(int userId) async {
    try {
      final user = await _authRepository.getUserById(userId);
      if (mounted) {
        setState(() {
          _partnerUser = user;
        });
      }
    } catch (e) {
      print('Failed to load partner user: $e');
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _chatController.leaveChatRoom();
    Get.delete<ChatController>(tag: widget.chatRoom.id.toString());
    super.dispose();
  }

  void _loadMoreMessages() {
    if (!_isLoadingMore && _chatController.hasMore) {
      setState(() {
        _isLoadingMore = true;
      });
      _chatController.loadMessages(loadMore: true).then((_) {
        setState(() {
          _isLoadingMore = false;
        });
      });
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _chatController.sendMessage(text);
    _messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Widget _buildPartnerInfo(String name, String userType, ThemeColors colors) {
    final profileImageUrl = _partnerUser?.profileImageUrl;
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.lightGreen,
              shape: BoxShape.circle,
            ),
            child: profileImageUrl != null && profileImageUrl.isNotEmpty
                ? ClipOval(
                    child: Image.network(
                      _fullImageUrl(profileImageUrl) ?? '',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'U',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Pretendard',
                            color: colors.black,
                          ),
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'U',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Pretendard',
                        color: colors.black,
                      ),
                    ),
                  ),
          ),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Pretendard',
                  color: colors.black,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.lightGreen,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  userType,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Pretendard',
                    color: colors.black,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _fullImageUrl(String? url) {
    if (url == null) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    final base = dotenv.env['BASE_URL'] ?? '';
    if (base.isEmpty) return url;
    if (url.startsWith('/')) return base + url;
    return '$base/$url';
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    final otherUserName = widget.chatRoom.getOtherUserName(widget.currentUserId);
    final otherUserType = widget.currentUserId == widget.chatRoom.sellerId 
        ? widget.chatRoom.buyerUserType ?? 'tree'
        : widget.chatRoom.sellerUserType ?? 'root';

    return Scaffold(
      backgroundColor: colors.white,
      appBar: AppBar(
        backgroundColor: colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: colors.black, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.chatRoom.productTitle,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'Pretendard',
            color: colors.black,
          ),
        ),
        centerTitle: false,
        titleSpacing: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.more_vert, color: colors.black, size: 20),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          _buildPartnerInfo(otherUserName, otherUserType, colors),
          Expanded(
            child: Obx(() {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _scrollToBottom();
              });

              if (_chatController.isLoading.value && _chatController.messages.isEmpty) {
                return Center(child: CircularProgressIndicator());
              }

              if (_chatController.error.value.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _chatController.error.value,
                        style: TextStyle(color: colors.black),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _chatController.loadMessages(),
                        child: Text('다시 시도'),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                controller: _scrollController,
                reverse: false,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _chatController.messages.length + (_isLoadingMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == 0 && _isLoadingMore) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final messageIndex = _isLoadingMore ? index - 1 : index;
                  if (messageIndex >= _chatController.messages.length) {
                    return SizedBox.shrink();
                  }

                  final message = _chatController.messages[messageIndex];
                  final nextMessage = messageIndex + 1 < _chatController.messages.length
                      ? _chatController.messages[messageIndex + 1]
                      : null;

                  return MessageBubble(
                    message: message,
                    nextMessage: nextMessage,
                    currentUserId: widget.currentUserId,
                  );
                },
              );
            }),
          ),
          Obx(() => MessageInput(
                controller: _messageController,
                onSend: _sendMessage,
                isSending: _chatController.isSending.value,
              )),
        ],
      ),
    );
  }
}
