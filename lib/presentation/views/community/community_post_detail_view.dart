import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:root_mobile/presentation/viewmodels/community/community_controller.dart';
import 'package:root_mobile/shared/styles/colors.dart';

class CommunityPostDetailView extends StatefulWidget {
  final int postId;

  const CommunityPostDetailView({super.key, required this.postId});

  @override
  State<CommunityPostDetailView> createState() => _CommunityPostDetailViewState();
}

class _CommunityPostDetailViewState extends State<CommunityPostDetailView> {
  final CommunityController controller = Get.find<CommunityController>();
  final TextEditingController _commentController = TextEditingController();
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    controller.loadPostDetail(widget.postId);
    controller.loadComments(postId: widget.postId, withReplies: true);
  }

  @override
  void dispose() {
    _commentController.dispose();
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
          icon: SvgPicture.asset(
            'assets/svgs/back.svg',
            width: 16,
            height: 16,
            color: colors.white,
          ),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Post',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFamily: 'Pretendard',
            color: colors.black,
          ),
        ),
      ),
      body: Obx(() {
        final post = controller.postDetail.value;
        if (post == null) {
          return Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPostHeader(post, colors),
                    SizedBox(height: 16),
                    if (post.body != null && post.body!.isNotEmpty) ...[
                      Text(
                        post.body!,
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Pretendard',
                          color: colors.black,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 16),
                    ],
                    if (post.imageUrls.isNotEmpty) ...[
                      ...post.imageUrls.map((url) => Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            url,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) => Container(
                              height: 200,
                              color: Colors.grey.shade300,
                              child: Icon(Icons.image_not_supported),
                            ),
                          ),
                        ),
                      )),
                      SizedBox(height: 16),
                    ],
                    _buildReactions(post, colors),
                    Divider(height: 32),
                    _buildCommentsSection(colors),
                  ],
                ),
              ),
            ),
            _buildCommentInput(colors),
          ],
        );
      }),
    );
  }

  Widget _buildPostHeader(dynamic post, ThemeColors colors) {
    final timeAgo = _getTimeAgo(post.createdAt);

    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: colors.lightGreen,
            shape: BoxShape.circle,
          ),
          child: post.author.profileImageUrl != null
              ? ClipOval(
                  child: Image.network(
                    post.author.profileImageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Center(
                      child: Text(
                        post.author.name.substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          fontSize: 20,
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
                    post.author.name.substring(0, 1).toUpperCase(),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Pretendard',
                      color: colors.black,
                    ),
                  ),
                ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                post.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Pretendard',
                  color: colors.black,
                ),
              ),
              SizedBox(height: 4),
              Text(
                '${post.author.name} • $timeAgo',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: 'Pretendard',
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReactions(dynamic post, ThemeColors colors) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _isLiked = !_isLiked;
            });
            controller.reactToPost(post.id, _isLiked ? 1 : 0);
          },
          child: Row(
            children: [
              Icon(
                _isLiked || post.reactionCount.likeCount > 0
                    ? Icons.favorite
                    : Icons.favorite_border,
                size: 24,
                color: _isLiked || post.reactionCount.likeCount > 0
                    ? Colors.red
                    : Colors.grey.shade600,
              ),
              SizedBox(width: 8),
              Text(
                '${post.reactionCount.likeCount + (_isLiked ? 1 : 0)}',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'Pretendard',
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 24),
        Row(
          children: [
            Icon(Icons.comment_outlined, size: 24, color: Colors.grey.shade600),
            SizedBox(width: 8),
            Text(
              '${post.commentCount}',
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Pretendard',
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCommentsSection(ThemeColors colors) {
    return Obx(() {
      if (controller.isLoadingComments.value && controller.comments.isEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(),
          ),
        );
      }

      if (controller.comments.isEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'No comments yet',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Pretendard',
                color: Colors.grey.shade500,
              ),
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Comments',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: 'Pretendard',
              color: colors.black,
            ),
          ),
          SizedBox(height: 16),
          ...controller.comments.map((comment) => _buildComment(comment, colors, 0)),
        ],
      );
    });
  }

  Widget _buildComment(dynamic comment, ThemeColors colors, int depth) {
    return Container(
      margin: EdgeInsets.only(bottom: 16, left: depth * 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.lightGreen,
                  shape: BoxShape.circle,
                ),
                child: comment.author.profileImageUrl != null
                    ? ClipOval(
                        child: Image.network(
                          comment.author.profileImageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => Center(
                            child: Text(
                              comment.author.name.substring(0, 1).toUpperCase(),
                              style: TextStyle(
                                fontSize: 16,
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
                          comment.author.name.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Pretendard',
                            color: colors.black,
                          ),
                        ),
                      ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comment.author.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Pretendard',
                        color: colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      comment.message,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Pretendard',
                        color: colors.black,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          _getTimeAgo(comment.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Pretendard',
                            color: Colors.grey.shade500,
                          ),
                        ),
                        SizedBox(width: 16),
                        GestureDetector(
                          onTap: () {
                            controller.reactToComment(comment.id, 1);
                          },
                          child: Row(
                            children: [
                              Icon(
                                comment.reactionCount.likeCount > 0
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 16,
                                color: comment.reactionCount.likeCount > 0
                                    ? Colors.red
                                    : Colors.grey.shade600,
                              ),
                              SizedBox(width: 4),
                              Text(
                                '${comment.reactionCount.likeCount}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'Pretendard',
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 16),
                        GestureDetector(
                          onTap: () {
                            _showReplyDialog(comment.id, colors);
                          },
                          child: Text(
                            'Reply',
                            style: TextStyle(
                              fontSize: 12,
                              fontFamily: 'Pretendard',
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (comment.replies.isNotEmpty) ...[
            SizedBox(height: 12),
            ...comment.replies.map((reply) => _buildComment(reply, colors, depth + 1)),
          ],
        ],
      ),
    );
  }

  Widget _buildCommentInput(ThemeColors colors) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _commentController,
              decoration: InputDecoration(
                hintText: 'Write a comment...',
                hintStyle: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Pretendard',
                  color: Colors.grey.shade500,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ),
          SizedBox(width: 8),
          GestureDetector(
            onTap: () async {
              if (_commentController.text.trim().isNotEmpty) {
                await controller.createComment(
                  postId: widget.postId,
                  message: _commentController.text.trim(),
                );
                _commentController.clear();
                await controller.loadComments(postId: widget.postId, withReplies: true);
              }
            },
            child: Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.lightGreen,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.send, color: colors.black, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  void _showReplyDialog(int parentId, ThemeColors colors) {
    final replyController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reply'),
        content: TextField(
          controller: replyController,
          decoration: InputDecoration(
            hintText: 'Write a reply...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (replyController.text.trim().isNotEmpty) {
                await controller.createComment(
                  postId: widget.postId,
                  message: replyController.text.trim(),
                  parentId: parentId,
                );
                Navigator.pop(context);
                await controller.loadComments(postId: widget.postId, withReplies: true);
              }
            },
            child: Text('Send'),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${difference.inDays ~/ 7}w ago';
    }
  }
}
