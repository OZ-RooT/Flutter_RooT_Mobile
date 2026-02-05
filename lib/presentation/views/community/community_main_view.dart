import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:root_mobile/presentation/viewmodels/community/community_controller.dart';
import 'package:root_mobile/presentation/views/community/community_detail_view.dart';
import 'package:root_mobile/presentation/views/community/community_post_detail_view.dart';
import 'package:root_mobile/presentation/widgets/tag.dart';
import 'package:root_mobile/shared/styles/colors.dart';
import 'package:root_mobile/presentation/widgets/badge.dart';
import 'package:root_mobile/presentation/widgets/channel_card.dart';
import 'package:root_mobile/presentation/widgets/my_channel_card.dart';
import 'package:root_mobile/core/models/community/community_list_response.dart';
import 'package:root_mobile/core/models/community/community_post_response.dart';
import 'package:root_mobile/presentation/views/community/create_community_view.dart';

class CommunityMainView extends StatefulWidget {
  const CommunityMainView({super.key});

  @override
  State<CommunityMainView> createState() => _CommunityMainViewState();
}

class _CommunityMainViewState extends State<CommunityMainView> {
  late final CommunityController _controller;
  final Set<int> _selectedRecommendTagIndices = {};

  @override
  void initState() {
    super.initState();
    _controller = Get.put(CommunityController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadCommunities();
      _controller.loadMyCommunities();
      _controller.loadRecommendedCommunities();
      if (_controller.myCommunities.isNotEmpty) {
        _controller.loadPosts(
          channelId: _controller.myCommunities.first.id,
          refresh: true,
        );
      }
    });
  }

  void _onRecommendTagTap(int index) {
    setState(() {
      if (_selectedRecommendTagIndices.contains(index)) {
        _selectedRecommendTagIndices.remove(index);
      } else {
        _selectedRecommendTagIndices.add(index);
      }
    });
  }

  List<String> _extractRecommendTags(List<CommunityListResponse> communities) {
    final allTags = <String>{};
    for (final community in communities) {
      allTags.addAll(community.tags);
    }
    return allTags.toList();
  }

  List<CommunityListResponse> _filterRecommendedCommunitiesByTags(List<CommunityListResponse> communities) {
    if (_selectedRecommendTagIndices.isEmpty) {
      return communities;
    }

    final allTags = _extractRecommendTags(communities);
    final selectedTags = _selectedRecommendTagIndices
        .where((index) => index >= 0 && index < allTags.length)
        .map((index) => allTags[index].replaceFirst('#', '').toLowerCase())
        .toSet();

    if (selectedTags.isEmpty) {
      return communities;
    }

    return communities.where((community) {
      final communityTags = community.tags
          .map((tag) => tag.replaceFirst('#', '').toLowerCase())
          .toSet();
      return selectedTags.any((selectedTag) => communityTags.contains(selectedTag));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    final categories = [
      {'name': 'Home Cafe', 'image': 'https://picsum.photos/300/300?random=1'},
      {
        'name': 'Bookstagram',
        'image': 'https://picsum.photos/300/300?random=2',
      },
      {'name': 'DIY', 'image': 'https://picsum.photos/300/300?random=3'},
      {'name': 'Fitness', 'image': 'https://picsum.photos/300/300?random=4'},
      {'name': 'Food', 'image': 'https://picsum.photos/300/300?random=5'},
    ];

    return Scaffold(
      backgroundColor: colors.white,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 150),
                  _buildCategories(categories, colors),
                  const SizedBox(height: 35),
                  _buildMyCommunitySection(_controller, colors),
                  const SizedBox(height: 40),
                  _buildRecommendSection(_controller, colors),
                  const SizedBox(height: 29),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              height: 11,
              color: const Color(0xFFF3F3F3),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 25),
                  _buildRecommendedPostsHeader(colors),
                  const SizedBox(height: 16),
                  _buildRecommendedPosts(_controller, colors),
                  const SizedBox(height: 20),
                ],
              ),
            ),
              ],
            ),
          ),
          Positioned(
            right: 30,
            bottom: 0,
            child: GestureDetector(
              onTap: () {
                Get.to(() => const CreateCommunityView());
              },
              child: SvgPicture.asset(
                'assets/svgs/community_floating_btn.svg',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(
    List<Map<String, dynamic>> categories,
    ThemeColors colors,
  ) {
    return SizedBox(
      height: 24,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final categoryName = category['name'] as String;
          final isSelected = _selectedRecommendTagIndices.contains(index);
          return Padding(
            padding: EdgeInsets.only(
              right: index == categories.length - 1 ? 0 : 8,
            ),
            child: Tag(
              name: categoryName,
              isSelected: isSelected,
              isCommunity: true,
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedRecommendTagIndices.remove(index);
                  } else {
                    _selectedRecommendTagIndices.add(index);
                  }
                });
              },
              image: Image.network(
                category['image']!,
                width: 24,
                height: 24,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => Container(
                  width: 24,
                  height: 24,
                  color: Colors.grey.shade300,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMyCommunitySection(
    CommunityController controller,
    ThemeColors colors,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Badge(name: "My Community"),
        const SizedBox(height: 10),
        Obx(
          () {
            final myCommunities = List<CommunityListResponse>.from(controller.myCommunities);
            
            return SizedBox(
              height: 43,
              child: myCommunities.isEmpty
                  ? _buildEmptyState(colors)
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: myCommunities.length,
                      itemBuilder: (context, index) {
                        final community = myCommunities[index];
                        return MyChannelCard(
                          name: community.name,
                          memberCount: community.postCount,
                          imageUrl:
                              'https://picsum.photos/60/60?random=${community.id + 100}',
                          onTap: () {
                            Get.to(
                              () =>
                                  CommunityDetailView(communityId: community.id),
                            );
                          },
                        );
                      },
                    ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecommendSection(
    CommunityController controller,
    ThemeColors colors,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          final recommendedCommunities = controller.recommendedCommunities;
          final tags = _extractRecommendTags(recommendedCommunities);
          final filteredCommunities = _filterRecommendedCommunitiesByTags(recommendedCommunities);
          
          if (tags.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Badge(name: "Recommend"),
                const SizedBox(height: 11),
                SizedBox(
                  height: 158,
                  child: _buildEmptyState(colors),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Badge(name: "Recommend"),
              const SizedBox(height: 11),
              SizedBox(
                height: 158,
                child: filteredCommunities.isEmpty
                    ? _buildEmptyState(colors)
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: filteredCommunities.length,
                        itemBuilder: (context, index) {
                          final community = filteredCommunities[index];
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index == filteredCommunities.length - 1 ? 0 : 12,
                            ),
                            child: ChannelCard(
                              name: community.name,
                              memberCount: community.postCount,
                              imageUrl:
                                  'https://picsum.photos/200/120?random=${community.id}',
                              showJoinButton: true,
                              onJoin: () {
                                controller.joinCommunity(community.id);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildRecommendedPostsHeader(ThemeColors colors) {
    return Row(
      children: [
        Text(
          'Recommended Posts',
          style: TextStyle(
            fontSize: 16,
            height: 19 / 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'Pretendard',
            color: colors.black,
          ),
        ),
        const SizedBox(width: 6),
        SvgPicture.asset(
          'assets/svgs/forward.svg',
          width: 4,
          height: 8,
          colorFilter: const ColorFilter.mode(
            Color(0xFF383838),
            BlendMode.srcIn,
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendedPosts(
    CommunityController controller,
    ThemeColors colors,
  ) {
    return Obx(() {
      final posts = controller.posts;
      
      if (posts.isEmpty) {
        return _buildEmptyState(colors);
      }

      return Column(
        children: posts.take(0).map((post) {
          return _buildPostCard(post: post, colors: colors);
        }).toList(),
      );
    });
  }

  Widget _buildPostCard({required dynamic post, required ThemeColors colors}) {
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
                            post.author.name.isNotEmpty
                                ? post.author.name.substring(0, 1).toUpperCase()
                                : 'U',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Pretendard',
                              color: colors.black,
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
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Pretendard',
                          color: colors.black,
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
                if (post.channelName != null)
                  Text(
                    post.channelName!,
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
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Pretendard',
                    color: colors.black,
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
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Pretendard',
                    color: colors.black,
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
                  _formatTimeAgo(post.createdAt),
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Pretendard',
                    color: Colors.grey.shade500,
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 20,
                      color: Colors.grey.shade600,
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
                    const SizedBox(width: 16),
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

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      final weeks = difference.inDays ~/ 7;
      if (weeks < 4) {
        return '${weeks}w ago';
      } else {
        final months = difference.inDays ~/ 30;
        if (months < 12) {
          return '${months}mo ago';
        } else {
          final years = difference.inDays ~/ 365;
          return '${years}y ago';
        }
      }
    }
  }

  Widget _buildEmptyState(ThemeColors colors) {
    return Container(
      height: 100,
      alignment: Alignment.center,
      child: Text(
        'No data available',
        style: TextStyle(
          fontSize: 14,
          fontFamily: 'Pretendard',
          color: Colors.grey.shade500,
        ),
      ),
    );
  }
}
