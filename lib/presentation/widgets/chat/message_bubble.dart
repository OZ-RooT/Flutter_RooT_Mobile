import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../core/models/chat/chat_message.dart';
import '../../../core/network/api/auth_repository.dart';
import '../../../core/models/auth/user_response.dart';
import '../../../shared/styles/colors.dart';

class MessageBubble extends StatelessWidget {
  final ChatMessage message;
  final ChatMessage? nextMessage;
  final int currentUserId;

  const MessageBubble({
    super.key,
    required this.message,
    this.nextMessage,
    required this.currentUserId,
  });

  bool get _isSameUserNext {
    if (nextMessage == null) return false;
    return nextMessage!.senderId == message.senderId;
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour > 12 ? dateTime.hour - 12 : (dateTime.hour == 0 ? 12 : dateTime.hour);
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatDate(DateTime dateTime) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
  }

  bool _shouldShowDate(ChatMessage? previousMessage) {
    if (previousMessage == null) return true;
    final prevDate = DateTime(
      previousMessage.createdAt.year,
      previousMessage.createdAt.month,
      previousMessage.createdAt.day,
    );
    final currentDate = DateTime(
      message.createdAt.year,
      message.createdAt.month,
      message.createdAt.day,
    );
    return prevDate != currentDate;
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);
    final isMe = message.isMine;
    final showDate = _shouldShowDate(null); // 이전 메시지 정보 필요시 수정

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDate)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(child: Divider(color: Color(0xFFE5E5E5), indent: 40, endIndent: 10)),
                Text(
                  _formatDate(message.createdAt),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Pretendard',
                    color: Color(0xFF8C8C8C),
                  ),
                ),
                Expanded(child: Divider(color: Color(0xFFE5E5E5), indent: 10, endIndent: 40)),
              ],
            ),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: _isSameUserNext ? 4 : 8),
          child: Row(
            mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isMe) ...[
                if (!_isSameUserNext)
                  _buildSenderAvatar(colors)
                else
                  SizedBox(width: 38), // 아바타 공간 유지
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (isMe) ...[
                    Padding(
                      padding: const EdgeInsets.only(right: 4, bottom: 2),
                      child: Icon(
                        Icons.check,
                        size: 14,
                        color: isMe ? colors.white : Color(0xff8c8c8c),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 4, bottom: 2),
                      child: Text(
                        _formatTime(message.createdAt),
                        style: TextStyle(
                          fontSize: 10,
                          color: isMe ? colors.white : Color(0xff8c8c8c),
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Pretendard',
                        ),
                      ),
                    ),
                  ],
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.65,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.red : colors.white,
                      border: Border.all(color: colors.black, width: 1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            message.message,
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Pretendard',
                              fontWeight: FontWeight.w400,
                              color: isMe ? colors.white : colors.black,
                              height: 1.3,
                            ),
                          ),
                        ),
                        if (!message.isSent && message.id == null)
                          Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(colors.black),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!isMe)
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 2),
                      child: Text(
                        _formatTime(message.createdAt),
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xff8c8c8c),
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Pretendard',
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSenderAvatar(ThemeColors colors) {
    return FutureBuilder<UserResponse?>(
      future: AuthRepository().getUserById(message.senderId),
      builder: (context, snapshot) {
        final profileImageUrl = snapshot.data?.profileImageUrl;
        
        return Container(
          width: 30,
          height: 30,
          margin: EdgeInsets.only(right: 8, bottom: 4),
          decoration: BoxDecoration(
            border: Border.all(color: colors.black, width: 1),
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: profileImageUrl != null && profileImageUrl.isNotEmpty
              ? ClipOval(
                  child: Image.network(
                    _fullImageUrl(profileImageUrl) ?? '',
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.person,
                      size: 20,
                      color: colors.black,
                    ),
                  ),
                )
              : Icon(Icons.person, size: 20, color: colors.black),
        );
      },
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
}
