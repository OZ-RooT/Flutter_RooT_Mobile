import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:root_mobile/presentation/viewmodels/community/community_controller.dart';
import 'package:root_mobile/shared/styles/colors.dart';
import 'package:root_mobile/presentation/views/community/community_post_detail_view.dart';
import 'package:root_mobile/core/models/community/community_post_response.dart';
import 'package:root_mobile/presentation/views/community/upload_post_view.dart';

enum CommunityTab { posts, photos, videos, tips, events, questions }

class CommunityDetailView extends StatefulWidget {
  final int communityId;

  const CommunityDetailView({super.key, required this.communityId});

  @override
  State<CommunityDetailView> createState() => _CommunityDetailViewState();
}

class _CommunityDetailViewState extends State<CommunityDetailView> {
  final CommunityController controller = Get.put(CommunityController());
  CommunityTab _selectedTab = CommunityTab.posts;
  bool _isJoined = false;

  @override
  void initState() {
    super.initState();
    controller.loadCommunityDetail(widget.communityId);
    controller.loadPosts(channelId: widget.communityId, refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return Scaffold(
      backgroundColor: colors.white,
      body: Column(
        children: [
          _buildHeader(colors),
          _buildTabs(colors),
          Expanded(child: _buildContent(colors)),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeColors colors) {
    return Obx(() {
      final community = controller.communityDetail.value;
      if (community == null) {
        return Container(
          height: 200,
          color: Colors.grey.shade200,
          child: Center(child: CircularProgressIndicator()),
        );
      }

      return SizedBox(
        height: 200,
        child: Stack(
          children: [
            SizedBox(
              width: double.infinity,
              height: 200,
                child: Image.network(
                  'https://picsum.photos/400/200?random=${community.id}',
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) =>
                      Container(color: colors.lightGreen),
              ),
            ),
            Positioned(
            top: 30,
            left: 15,
            child: IconButton(
              icon: SvgPicture.asset(
                'assets/svgs/back.svg',
                width: 16,
                height: 16,
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
              onPressed: () => Get.back(),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
                padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                          width: 60,
                          height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.white, width: 3),
                          color: colors.white,
                        ),
                        child: ClipOval(
                          child: Image.network(
                              'https://picsum.photos/60/60?random=${community.id + 100}',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) =>
                                Container(color: colors.lightGreen),
                          ),
                        ),
                      ),
                        const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              community.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Pretendard',
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'By ${community.owner.name}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontFamily: 'Pretendard',
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                              if (community.description != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  community.description!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: 'Pretendard',
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                  maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.black,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isJoined = !_isJoined;
                            });
                            controller.joinCommunity(community.id);
                          },
                          child: Text(
                            _isJoined ? 'JOINED' : 'JOIN',
                              style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Pretendard',
                                color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        ),
      );
    });
  }

  Widget _buildTabs(ThemeColors colors) {
    final tabs = [
      {'name': 'Posts', 'tab': CommunityTab.posts},
      {'name': 'Photos', 'tab': CommunityTab.photos},
      {'name': 'Videos', 'tab': CommunityTab.videos},
      {'name': 'Tips', 'tab': CommunityTab.tips},
      {'name': 'Events', 'tab': CommunityTab.events},
      {'name': 'Questions', 'tab': CommunityTab.questions},
    ];

    return Container(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16),
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final isSelected = _selectedTab == tab['tab'];
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedTab = tab['tab'] as CommunityTab;
              });
            },
            child: Container(
              margin: EdgeInsets.only(right: 8),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? colors.lightYellow : colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: colors.black,
                  width: isSelected ? 0 : 1,
                ),
              ),
              child: Center(
                child: Text(
                  tab['name'] as String,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Pretendard',
                    color: colors.black,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(ThemeColors colors) {
    switch (_selectedTab) {
      case CommunityTab.posts:
        return _buildPostsContent(colors);
      case CommunityTab.photos:
        return _buildPhotosContent(colors);
      case CommunityTab.videos:
        return _buildVideosContent(colors);
      case CommunityTab.tips:
        return _buildTipsContent(colors);
      default:
      return Center(
        child: Text(
          '${_selectedTab.name.toUpperCase()} coming soon',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Pretendard',
            color: Colors.grey.shade500,
          ),
        ),
      );
    }
    }

  Widget _buildPostsContent(ThemeColors colors) {
    return Obx(() {
      if (controller.isLoadingPosts.value && controller.posts.isEmpty) {
        return Center(child: CircularProgressIndicator());
      }

      if (controller.posts.isEmpty) {
        return _buildEmptyWithUpload(colors, 'No posts yet');
      }

      return RefreshIndicator(
        onRefresh: () async {
          await controller.loadPosts(
            channelId: widget.communityId,
            refresh: true,
          );
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.posts.length + 1,
          itemBuilder: (context, index) {
            if (index == controller.posts.length) {
              return _buildUploadButton(colors, 'Upload');
            }
            final post = controller.posts[index];
            return _buildPostCard(post: post, colors: colors);
          },
        ),
      );
    });
  }

  Widget _buildPhotosContent(ThemeColors colors) {
    return Obx(() {
      final posts = controller.posts;
      final photoPosts = posts.where((post) => post.thumbnailUrl != null).toList();

      if (photoPosts.isEmpty) {
        return _buildEmptyWithUpload(colors, 'No photos yet');
      }

      return RefreshIndicator(
        onRefresh: () async {
          await controller.loadPosts(
            channelId: widget.communityId,
            refresh: true,
          );
        },
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemCount: photoPosts.length + 1,
          itemBuilder: (context, index) {
            if (index == photoPosts.length) {
              return _buildUploadGridItem(colors);
            }
            final post = photoPosts[index];
            return _buildPhotoGridItem(post, colors);
          },
        ),
      );
    });
  }

  Widget _buildVideosContent(ThemeColors colors) {
    return Obx(() {
      final posts = controller.posts;
      final videoPosts = posts.where((post) => 
        post.title.toLowerCase().contains('video') || 
        post.body?.toLowerCase().contains('video') == true
      ).toList();

      if (videoPosts.isEmpty) {
        return _buildEmptyWithUpload(colors, 'No videos yet');
      }

      return RefreshIndicator(
        onRefresh: () async {
          await controller.loadPosts(
            channelId: widget.communityId,
            refresh: true,
          );
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: videoPosts.length + 1,
          itemBuilder: (context, index) {
            if (index == videoPosts.length) {
              return _buildUploadButton(colors, 'Upload');
            }
            final post = videoPosts[index];
            return _buildVideoCard(post, colors);
          },
        ),
      );
    });
  }

  Widget _buildTipsContent(ThemeColors colors) {
    return Obx(() {
      final posts = controller.posts;
      final tipPosts = posts.where((post) => 
        post.title.toLowerCase().contains('tip') || 
        post.title.toLowerCase().contains('reminder') ||
        post.body?.toLowerCase().contains('tip') == true
      ).toList();

      if (tipPosts.isEmpty) {
        return _buildEmptyWithUpload(colors, 'No tips yet');
      }

      return RefreshIndicator(
        onRefresh: () async {
          await controller.loadPosts(
            channelId: widget.communityId,
            refresh: true,
          );
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tipPosts.length + 1,
          itemBuilder: (context, index) {
            if (index == tipPosts.length) {
              return _buildUploadButton(colors, 'Upload');
            }
            final post = tipPosts[index];
            return _buildTipCard(post, colors);
          },
        ),
      );
    });
  }

  Widget _buildEmptyWithUpload(ThemeColors colors, String message) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Pretendard',
                color: Colors.grey.shade500,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: _buildUploadButton(colors, 'Upload'),
        ),
      ],
    );
  }

  Widget _buildUploadButton(ThemeColors colors, String text) {
    UploadCategory category;
    switch (_selectedTab) {
      case CommunityTab.posts:
        category = UploadCategory.posts;
        break;
      case CommunityTab.photos:
        category = UploadCategory.photos;
        break;
      case CommunityTab.videos:
        category = UploadCategory.videos;
        break;
      case CommunityTab.tips:
        category = UploadCategory.tips;
        break;
      default:
        category = UploadCategory.posts;
    }

    return GestureDetector(
      onTap: () {
        Get.to(() => UploadPostView(
          communityId: widget.communityId,
          initialCategory: category,
        ));
      },
      child: Container(
        width: double.infinity,
        height: 50,
        margin: const EdgeInsets.only(top: 16),
        decoration: BoxDecoration(
          color: colors.lightYellow,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'Pretendard',
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoGridItem(dynamic post, ThemeColors colors) {
    return GestureDetector(
      onTap: () {
        Get.to(() => CommunityPostDetailView(postId: post.id));
      },
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              post.thumbnailUrl ?? 'https://picsum.photos/200/200?random=${post.id}',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => Container(
                color: Colors.grey.shade300,
                child: const Icon(Icons.image_not_supported),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    post.author.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Pretendard',
                      color: Colors.white,
                    ),
                  ),
                  if (post.title.isNotEmpty)
                    Text(
                      '#${post.title.toLowerCase().replaceAll(' ', '')}',
                      style: TextStyle(
                        fontSize: 10,
                        fontFamily: 'Pretendard',
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadGridItem(ThemeColors colors) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate,
              size: 32,
              color: Colors.grey.shade600,
            ),
            const SizedBox(height: 8),
            Text(
              'Upload',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Pretendard',
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoCard(dynamic post, ThemeColors colors) {
    return GestureDetector(
      onTap: () {
        Get.to(() => CommunityPostDetailView(postId: post.id));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  child: Image.network(
                    post.thumbnailUrl ?? 'https://picsum.photos/400/300?random=${post.id}',
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      height: 200,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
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
                                      post.author.name.isNotEmpty
                                          ? post.author.name.substring(0, 1).toUpperCase()
                                          : 'U',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  post.author.name.isNotEmpty
                                      ? post.author.name.substring(0, 1).toUpperCase()
                                      : 'U',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          post.author.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Pretendard',
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (post.body != null && post.body!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      post.body!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'Pretendard',
                        color: Colors.black,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipCard(dynamic post, ThemeColors colors) {
    return GestureDetector(
      onTap: () {
        Get.to(() => CommunityPostDetailView(postId: post.id));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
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
                                post.author.name.isNotEmpty
                                    ? post.author.name.substring(0, 1).toUpperCase()
                                    : 'U',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Pretendard',
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            post.author.name.isNotEmpty
                                ? post.author.name.substring(0, 1).toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Pretendard',
                              color: Colors.black,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Pretendard',
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        post.author.name,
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
            ),
            if (post.body != null && post.body!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                post.body!,
                style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Pretendard',
                  color: Colors.black,
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard({required dynamic post, required ThemeColors colors}) {
    final timeAgo = _getTimeAgo(post.createdAt);
    final hasThumbnail = post.thumbnailUrl != null && post.thumbnailUrl!.isNotEmpty;
    CommunityPostResponse? postResponse;
    if (post is CommunityPostResponse) {
      postResponse = post;
    }
    final hasImageUrls = postResponse != null && postResponse.imageUrls.isNotEmpty;
    final List<String> imageUrls = hasImageUrls 
        ? postResponse.imageUrls 
        : (hasThumbnail 
            ? [post.thumbnailUrl!] 
            : ['https://picsum.photos/400/300?random=${post.id}']);
    final hasImages = imageUrls.isNotEmpty;
    final imageCount = imageUrls.length;

    return GestureDetector(
      onTap: () {
        Get.to(() => CommunityPostDetailView(postId: post.id));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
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
                                post.author.name.isNotEmpty
                                    ? post.author.name.substring(0, 1).toUpperCase()
                                    : 'U',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Pretendard',
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            post.author.name.isNotEmpty
                                ? post.author.name.substring(0, 1).toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Pretendard',
                              color: Colors.black,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.author.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Pretendard',
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _getUsernameFromAuthor(post.author),
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'Pretendard',
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  controller.communityDetail.value?.name ?? 'Community',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Pretendard',
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            if (post.body != null && post.body!.isNotEmpty) ...[
              const SizedBox(height: 12),
              if (hasImages && imageCount > 0) ...[
              Text(
                post.body!,
                  style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'Pretendard',
                    color: Colors.black,
                  height: 1.5,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                _buildPostImages(imageUrls, imageCount),
              ] else ...[
                Text(
                  post.body!,
                  style: const TextStyle(
                    fontSize: 14,
                    fontFamily: 'Pretendard',
                    color: Colors.black,
                    height: 1.5,
                  ),
                ),
              ],
            ] else if (hasImages && imageCount > 0) ...[
              const SizedBox(height: 12),
              _buildPostImages(imageUrls, imageCount),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  timeAgo,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Pretendard',
                    color: Colors.grey.shade500,
                  ),
                ),
                Row(
                  children: [
                GestureDetector(
                  onTap: () {
                    controller.reactToPost(post.id, 1);
                  },
                  child: Row(
                    children: [
                      Icon(
                        post.reactionCount.likeCount > 0
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 20,
                        color: post.reactionCount.likeCount > 0
                            ? Colors.red
                            : Colors.grey.shade600,
                      ),
                          const SizedBox(width: 4),
                      Text(
                        '${post.reactionCount.likeCount}',
                        style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Pretendard',
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                    const SizedBox(width: 16),
                Row(
                  children: [
                    Icon(
                      Icons.comment_outlined,
                      size: 20,
                      color: Colors.grey.shade600,
                    ),
                        const SizedBox(width: 4),
                    Text(
                      '${post.commentCount}',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Pretendard',
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
          ],
        ),
      ),
    );
  }

  String _getUsernameFromAuthor(dynamic author) {
    if (author.name == 'Blue Day') return 'sprout';
    if (author.name == 'Mia') return 'tree';
    if (author.name == 'Alex') return 'birdlover';
    if (author.name == 'Sam') return 'parrotfan';
    if (author.name == 'Jordan') return 'feathers';
    return author.name.toLowerCase().replaceAll(' ', '');
  }

  Widget _buildPostImages(List<String> imageUrls, int imageCount) {
    if (imageCount == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrls[0],
          width: double.infinity,
          height: 200,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => Container(
            height: 200,
            color: Colors.grey.shade300,
            child: const Icon(Icons.image_not_supported),
          ),
        ),
      );
    }

    return Row(
      children: List.generate(
        imageCount > 2 ? 2 : imageCount,
        (index) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == 0 && imageCount > 1 ? 8 : 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.network(
                    imageUrls[index],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image_not_supported),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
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
