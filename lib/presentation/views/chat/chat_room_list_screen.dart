import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import '../../../core/models/chat/chat_room.dart';
import '../../../presentation/viewmodels/chat/chat_room_controller.dart';
import '../../../presentation/viewmodels/auth/auth_controller.dart';
import '../../../core/network/api/auth_repository.dart';
import '../../../core/models/auth/user_response.dart';
import '../../../shared/styles/colors.dart';
import 'chat_screen.dart';

enum ChatFilter { all, unread, buying, selling, reserved, completed }

class ChatRoomListScreen extends StatefulWidget {
  const ChatRoomListScreen({super.key});

  @override
  State<ChatRoomListScreen> createState() => _ChatRoomListScreenState();
}

class _ChatRoomListScreenState extends State<ChatRoomListScreen> {
  ChatFilter _selectedFilter = ChatFilter.all;
  final AuthRepository _authRepository = AuthRepository();
  final Map<int, UserResponse?> _userCache = {};

  @override
  void initState() {
    super.initState();
    final authController = Get.put(AuthController(), permanent: true);
    if (authController.user.value == null && authController.isLoggedIn) {
      authController.refreshCurrentUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);
    final chatRoomController = Get.put(ChatRoomController());
    final authController = Get.put(AuthController(), permanent: true);

    return Scaffold(
      backgroundColor: colors.white,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 100),
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 49, bottom: 10),
            child: Text(
              'Recent Chats',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                fontFamily: 'Pretendard',
                color: colors.black,
              ),
            ),
          ),
          _buildFilterList(colors),
          SizedBox(height: 29),
          Expanded(
            child: Obx(() {
              if (chatRoomController.isLoading.value) {
                return Center(child: CircularProgressIndicator());
              }

              if (chatRoomController.error.value.isNotEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        chatRoomController.error.value,
                        style: TextStyle(color: colors.black),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => chatRoomController.loadChatRooms(),
                        child: Text('다시 시도'),
                      ),
                    ],
                  ),
                );
              }

              if (chatRoomController.chatRooms.isEmpty) {
                return Center(
                  child: Text(
                    '채팅방이 없습니다',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF8C8C8C),
                      fontFamily: 'Pretendard',
                    ),
                  ),
                );
              }

              final currentUserId = authController.user.value?.id;

              if (currentUserId == null && _selectedFilter != ChatFilter.all) {
                if (authController.isLoggedIn) {
                  authController.refreshCurrentUser();
                }
                return Center(
                  child: Text(
                    '사용자 정보를 불러오는 중...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF8C8C8C),
                      fontFamily: 'Pretendard',
                    ),
                  ),
                );
              }

              final rooms = chatRoomController.chatRooms;
              return RefreshIndicator(
                onRefresh: () => chatRoomController.loadChatRooms(),
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: rooms.length,
                  separatorBuilder: (context, index) => Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFB8B8B8),
                  ),
                  itemBuilder: (context, index) {
                    final room = rooms[index];
                    final userId = currentUserId ?? room.sellerId;
                    final otherUserId = room.getOtherUserId(userId);
                    final isFirst = index == 0;
                    final isLast = index == rooms.length - 1;
                    return _buildChatItem(room, userId, otherUserId, colors, isFirst, isLast);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterList(ThemeColors colors) {
    final chatRoomController = Get.find<ChatRoomController>();

    final filterLabels = {
      ChatFilter.all: 'All',
      ChatFilter.unread: 'Unread',
      ChatFilter.buying: 'Buying',
      ChatFilter.selling: 'Selling',
      ChatFilter.reserved: 'Reserved',
      ChatFilter.completed: 'Complete',
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: ChatFilter.values.map((filter) {
          final isSelected = _selectedFilter == filter;
          final label = filterLabels[filter] ?? filter.name.capitalizeFirst!;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedFilter = filter;
              });
              chatRoomController.loadChatRooms(filter: filter.name);
            },
            child: Container(
              margin: EdgeInsets.only(right: 8),
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected ? colors.lightOrange : colors.white,
                border: Border.all(color: colors.black, width: 1),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  height: 14 / 12,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Pretendard',
                  color: colors.black,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChatItem(
    ChatRoom room,
    int currentUserId,
    int otherUserId,
    ThemeColors colors,
    bool isFirst,
    bool isLast,
  ) {
    final otherUserName = room.getOtherUserName(currentUserId);
    final lastMessageTime = room.lastMessageTime ?? room.createdAt;
    final timeText = _formatTime(lastMessageTime);
    final hasMessage = room.lastMessage != null && room.lastMessage!.isNotEmpty;
    final otherUserType = currentUserId == room.sellerId
        ? room.buyerUserType ?? 'tree'
        : room.sellerUserType ?? 'root';

    return Column(
      children: [
        if (isFirst)
          Container(
            height: 1,
            color: Color(0xFFB8B8B8),
          ),
        InkWell(
          onTap: () {
            Get.to(() => ChatScreen(chatRoom: room, currentUserId: currentUserId));
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: room.unreadCount > 0 ? Color(0xFFFFF3F0) : null,
            ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildAvatarWithUserId(otherUserId, otherUserName, colors),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        otherUserName,
                        style: TextStyle(
                          fontSize: 14,
                          height: 17 / 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Pretendard',
                          color: colors.black,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        otherUserType,
                        style: TextStyle(
                          fontSize: 10,
                          height: 12 / 10,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Pretendard',
                          color: Color(0xFF717171),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        hasMessage ? room.lastMessage! : '메시지가 없습니다',
                        style: TextStyle(
                          fontSize: 12,
                          height: 14 / 12,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Pretendard',
                          color: room.unreadCount > 0
                              ? colors.black
                              : Color(0xFF717171),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(width: 2),
                      Text(
                        '•$timeText',
                        style: TextStyle(
                          fontSize: 10,
                          height: 12 / 10,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Pretendard',
                          color: room.unreadCount > 0
                              ? colors.lightOrange
                              : Color(0xFF717171),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (room.unreadCount > 0) ...[
              Container(
                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: colors.lightOrange,
                  border: Border.all(color: colors.black, width: 0.7),
                ),
                child: Text(
                  room.unreadCount > 99 ? '99+' : room.unreadCount.toString(),
                  style: TextStyle(
                    fontSize: 10,
                    height: 12 / 10,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Pretendard',
                    color: colors.black,
                  ),
                ),
              ),
            ],
          ],
            ),
          ),
        ),
        if (isLast)
          Container(
            height: 1,
            color: Color(0xFFB8B8B8),
          ),
      ],
    );
  }

  Widget _buildAvatarWithUserId(
    int userId,
    String userName,
    ThemeColors colors,
  ) {
    if (_userCache.containsKey(userId)) {
      final user = _userCache[userId];
      return _buildAvatar(user?.profileImageUrl, userName, colors);
    }

    return FutureBuilder<UserResponse?>(
      future: _authRepository.getUserById(userId),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          _userCache[userId] = snapshot.data;
          return _buildAvatar(snapshot.data?.profileImageUrl, userName, colors);
        }
        return _buildAvatar(null, userName, colors);
      },
    );
  }

  Widget _buildAvatar(
    String? profileImageUrl,
    String userName,
    ThemeColors colors,
  ) {
    return ClipRRect(
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          border: Border.all(color: colors.black, width: 1),
          color: colors.black,
        ),
        child: profileImageUrl != null && profileImageUrl.isNotEmpty
            ? Image.network(
                _fullImageUrl(profileImageUrl) ?? '',
                width: 24,
                height: 24,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }
                  return Container(
                    width: 24,
                    height: 24,
                    color: Colors.grey.shade300,
                  );
                },
                errorBuilder: (context, error, stackTrace) =>
                    _buildAvatarPlaceholder(userName, colors),
              )
            : _buildAvatarPlaceholder(userName, colors),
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

  Widget _buildAvatarPlaceholder(String userName, ThemeColors colors) {
    return Icon(Icons.person, color: colors.white, size: 20);
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return '방금';
    } else if (difference.inMinutes < 60) {
      return '-${difference.inMinutes}min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.month}/${dateTime.day}';
    }
  }
}
