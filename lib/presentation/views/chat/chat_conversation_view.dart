import 'package:flutter/material.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class ChatConversationView extends StatefulWidget {
  final int chatId;
  final String userName;
  final String productTitle;
  final int productPrice;

  const ChatConversationView({
    super.key,
    required this.chatId,
    required this.userName,
    required this.productTitle,
    required this.productPrice,
  });

  @override
  State<ChatConversationView> createState() => _ChatConversationViewState();
}

class _ChatConversationViewState extends State<ChatConversationView> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {'text': 'hiiii', 'isMe': true, 'time': '2:21'},
    {'text': 'are these locally grown?', 'isMe': true, 'time': '2:21'},
    {
      'text': 'Yes, they\'re from a nearby farm and picked this morning.',
      'isMe': false,
      'time': '2:23',
    },
    {
      'text': 'Nice. Are they sweet or more tart?',
      'isMe': true,
      'time': '2:23',
    },
    {'text': 'They\'re crisp and sweet', 'isMe': false, 'time': '2:26'},
    {'text': 'great for eating fresh.', 'isMe': false, 'time': '2:27'},
    {'text': 'Thats Goooood', 'isMe': true, 'time': '2:31'},
    {'text': 'How muck for a bag?', 'isMe': true, 'time': '2:31'},
    {'text': 'It\'s \$5 per bag', 'isMe': false, 'time': '2:31'},
    {
      'text': 'Nahhhhhhhhhhh\nAny chance for a discount?',
      'isMe': true,
      'time': '2:32',
    },
    {'text': 'Well...', 'isMe': false, 'time': '2:32'},
    {'text': 'um', 'isMe': false, 'time': '2:32'},
  ];

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    setState(() {
      _messages.add({
        'text': _messageController.text.trim(),
        'isMe': true,
        'time': _getCurrentTime(),
      });
    });

    _messageController.clear();
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    return '${now.hour}:${now.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return Scaffold(
      backgroundColor: colors.white,
      appBar: AppBar(
        backgroundColor: colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '\$${widget.productPrice} ${widget.productTitle}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: 'Pretendard',
            color: colors.black,
          ),
        ),
        centerTitle: false,
        titleSpacing: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.more_horiz, color: colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [_buildUserInfo(colors), _buildMessagesList(colors)],
              ),
            ),
          ),
          _buildMessageInput(colors),
        ],
      ),
    );
  }

  Widget _buildUserInfo(ThemeColors colors) {
    return Column(
      children: [
        SizedBox(height: 20),
        Container(
          width: 25,
          height: 25,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.black, width: 1),
            image: DecorationImage(
              image: NetworkImage('https://via.placeholder.com/150'),
              fit: BoxFit.cover,
            ),
          ),
          child: Icon(Icons.person, color: colors.black, size: 25),
        ),
        SizedBox(height: 10),
        Text(
          widget.userName,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFamily: 'Pretendard',
            color: colors.black,
          ),
        ),
        Text(
          'root',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            fontFamily: 'Pretendard',
            color: Color(0xFF717171),
          ),
        ),
        SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Divider(
                color: Color(0xFFE5E5E5),
                indent: 40,
                endIndent: 10,
              ),
            ),
            Text(
              'Jul 9, 2025',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                fontFamily: 'Pretendard',
                color: Color(0xFF8C8C8C),
              ),
            ),
            Expanded(
              child: Divider(
                color: Color(0xFFE5E5E5),
                indent: 10,
                endIndent: 40,
              ),
            ),
          ],
        ),
        SizedBox(height: 24),
      ],
    );
  }

  Widget _buildMessagesList(ThemeColors colors) {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final nextMessage = index + 1 < _messages.length
            ? _messages[index + 1]
            : null;
        final isSameUserNext =
            nextMessage != null && nextMessage['isMe'] == message['isMe'];
        return _buildMessageBubble(message, isSameUserNext, colors);
      },
    );
  }

  Widget _buildMessageBubble(
    Map<String, dynamic> message,
    bool isSameUserNext,
    ThemeColors colors,
  ) {
    final isMe = message['isMe'] as bool;
    final text = message['text'] as String;
    final time = message['time'] as String;

    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            Container(
              width: 30,
              height: 30,
              margin: EdgeInsets.only(right: 8, bottom: 4),
              decoration: BoxDecoration(
                border: Border.all(color: colors.black, width: 1),
                color: Colors.white,
              ),
              child: Icon(Icons.person, size: 20, color: colors.black),
            ),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (isMe)
                Padding(
                  padding: const EdgeInsets.only(right: 4, bottom: 2),
                  child: Text(
                    time,
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xff8c8c8c),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.65,
                ),
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isMe ? colors.lightOrange : colors.white,
                  border: Border.all(color: colors.black, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      offset: Offset(0, 2),
                      blurRadius: 2,
                    ),
                  ],
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Pretendard',
                    fontWeight: FontWeight.w400,
                    color: colors.black,
                    height: 1.3,
                  ),
                ),
              ),
              if (!isMe)
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 2),
                  child: Text(
                    time,
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xff8c8c8c),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(ThemeColors colors) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E5E5))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.add, color: Color(0xFF8C8C8C), size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Color(0xFFC4C4C4)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Type a message',
                        hintStyle: TextStyle(
                          color: Color(0xFF787878),
                          fontSize: 14,
                          height: 17 / 14,
                          fontFamily: 'Pretendard',
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 9.5,
                          vertical: 10.5,
                        ),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12),
          GestureDetector(
            onTap: _sendMessage,
            child: Icon(Icons.send, color: colors.black, size: 24),
          ),
        ],
      ),
    );
  }
}
