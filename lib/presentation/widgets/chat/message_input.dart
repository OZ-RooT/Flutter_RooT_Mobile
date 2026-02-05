import 'package:flutter/material.dart';
import '../../../shared/styles/colors.dart';

class MessageInput extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isSending;

  const MessageInput({
    super.key,
    required this.controller,
    required this.onSend,
    this.isSending = false,
  });

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  bool _showAttachmentOptions = false;

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_showAttachmentOptions)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFE5E5E5)),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showAttachmentOptions = false;
                    });
                  },
                  child: Icon(Icons.close, color: Color(0xFF8C8C8C), size: 24),
                ),
                SizedBox(width: 24),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showAttachmentOptions = false;
                    });
                  },
                  child: Row(
                    children: [
                      Icon(Icons.camera_alt, color: Color(0xFF8C8C8C), size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Camera',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Pretendard',
                          color: colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 32),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showAttachmentOptions = false;
                    });
                  },
                  child: Row(
                    children: [
                      Icon(Icons.image, color: Color(0xFF8C8C8C), size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Gallery',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Pretendard',
                          color: colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colors.white,
            border: Border(
              top: BorderSide(color: Color(0xFFE5E5E5)),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showAttachmentOptions = !_showAttachmentOptions;
                  });
                },
                child: Icon(
                  _showAttachmentOptions ? Icons.close : Icons.add,
                  color: Color(0xFF8C8C8C),
                  size: 28,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Color(0xFFC4C4C4)),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: TextField(
                    controller: widget.controller,
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'Pretendard',
                    ),
                    decoration: InputDecoration(
                      hintText: 'Type a message',
                      hintStyle: TextStyle(
                        color: Color(0xFF8C8C8C),
                        fontSize: 14,
                        fontFamily: 'Pretendard',
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      isDense: true,
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) {
                      if (widget.controller.text.trim().isNotEmpty && !widget.isSending) {
                        widget.onSend();
                      }
                    },
                  ),
                ),
              ),
              SizedBox(width: 12),
              GestureDetector(
                onTap: widget.isSending ? null : widget.onSend,
                child: Icon(
                  Icons.send,
                  color: widget.isSending ? Color(0xFF8C8C8C) : colors.black,
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
