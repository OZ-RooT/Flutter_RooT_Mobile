import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:root_mobile/shared/styles/colors.dart';
import 'package:root_mobile/presentation/viewmodels/community/community_controller.dart';
import 'package:root_mobile/core/network/api/image_api.dart';

enum UploadCategory { posts, photos, videos, tips }

class UploadPostView extends StatefulWidget {
  final int communityId;
  final UploadCategory initialCategory;

  const UploadPostView({
    super.key,
    required this.communityId,
    this.initialCategory = UploadCategory.posts,
  });

  @override
  State<UploadPostView> createState() => _UploadPostViewState();
}

class _UploadPostViewState extends State<UploadPostView> {
  final TextEditingController _textController = TextEditingController();
  final CommunityController _controller = Get.find<CommunityController>();
  final ImageApi _imageApi = ImageApi();
  
  UploadCategory _selectedCategory = UploadCategory.posts;
  List<File> _selectedImages = [];
  File? _selectedVideo;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  int _getMaxLength() {
    switch (_selectedCategory) {
      case UploadCategory.posts:
        return 500;
      case UploadCategory.photos:
        return 15;
      case UploadCategory.videos:
        return 40;
      case UploadCategory.tips:
        return 500;
    }
  }

  String _getPlaceholder() {
    switch (_selectedCategory) {
      case UploadCategory.posts:
        return "Share what's on your mind...";
      case UploadCategory.photos:
        return "Type a single keyword";
      case UploadCategory.videos:
        return "Enter video title";
      case UploadCategory.tips:
        return "Share your tip...";
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    
    if (_selectedCategory == UploadCategory.photos) {
      final XFile? image = await picker.pickImage(source: source);
      if (image != null) {
        setState(() {
          _selectedImages = [File(image.path)];
        });
      }
    } else {
      final List<XFile> images = await picker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() {
          _selectedImages.addAll(images.map((x) => File(x.path)));
        });
      }
    }
  }

  Future<void> _pickVideo(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? video = await picker.pickVideo(source: source);
    
    if (video != null) {
      setState(() {
        _selectedVideo = File(video.path);
      });
    }
  }

  Future<void> _uploadPost() async {
    if (_textController.text.trim().isEmpty) {
      Get.snackbar('알림', '내용을 입력해주세요', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (_textController.text.length > _getMaxLength()) {
      Get.snackbar('알림', '최대 ${_getMaxLength()}자까지 입력 가능합니다', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      List<int>? imageIds;
      
      if (_selectedImages.isNotEmpty) {
        imageIds = [];
        for (final imageFile in _selectedImages) {
          final imageId = await _imageApi.uploadImage(imageFile);
          if (imageId != null) {
            final id = int.tryParse(imageId);
            if (id != null) {
              imageIds.add(id);
            }
          }
        }
      }

      final title = _selectedCategory == UploadCategory.videos 
          ? _textController.text.trim()
          : (_selectedCategory == UploadCategory.photos 
              ? '#${_textController.text.trim().replaceAll('#', '')}'
              : _textController.text.trim().split('\n').first);

      final body = _selectedCategory == UploadCategory.posts || _selectedCategory == UploadCategory.tips
          ? _textController.text.trim()
          : null;

      final result = await _controller.createPost(
        channelId: widget.communityId,
        title: title,
        body: body,
        imageIds: imageIds,
      );

      if (result != null) {
        Get.back();
        Get.snackbar('성공', '게시글이 업로드되었습니다', snackPosition: SnackPosition.BOTTOM);
        _controller.loadPosts(channelId: widget.communityId, refresh: true);
      } else {
        Get.snackbar('오류', '게시글 업로드에 실패했습니다', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('오류', '게시글 업로드에 실패했습니다: $e', snackPosition: SnackPosition.BOTTOM);
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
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
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: _buildCategoryDropdown(colors),
        actions: [
          TextButton(
            onPressed: _isUploading ? null : _uploadPost,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: colors.lightYellow,
                borderRadius: BorderRadius.circular(8),
              ),
              child: _isUploading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'UPLOAD',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Pretendard',
                        color: Colors.black,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_selectedCategory == UploadCategory.videos) {
                            _pickVideo(ImageSource.gallery);
                          } else {
                            _pickImage(ImageSource.gallery);
                          }
                        },
                        child: Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.only(top: 2, right: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(
                            Icons.image,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _textController,
                          maxLines: null,
                          maxLength: _getMaxLength(),
                          decoration: InputDecoration(
                            hintText: _getPlaceholder(),
                            hintStyle: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Pretendard',
                              color: Colors.grey.shade400,
                            ),
                            border: InputBorder.none,
                            counterText: '',
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            fontFamily: 'Pretendard',
                            color: Colors.black,
                          ),
                          onChanged: (value) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  if (_selectedCategory == UploadCategory.posts || _selectedCategory == UploadCategory.tips) ...[
                    if (_selectedImages.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _selectedImages.asMap().entries.map((entry) {
                          final index = entry.key;
                          final image = entry.value;
                          return Stack(
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    image,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedImages.removeAt(index);
                                    });
                                  },
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: const BoxDecoration(
                                      color: Colors.black,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                  if (_selectedCategory == UploadCategory.photos) ...[
                    if (_selectedImages.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        height: 300,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            _selectedImages.first,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ],
                  if (_selectedCategory == UploadCategory.videos) ...[
                    if (_selectedVideo != null) ...[
                      const SizedBox(height: 16),
                      Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 300,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _selectedVideo!,
                                fit: BoxFit.cover,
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
                    ],
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    if (_selectedCategory == UploadCategory.videos) {
                      _pickVideo(ImageSource.camera);
                    } else {
                      _pickImage(ImageSource.camera);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.camera_alt,
                      size: 24,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () {
                    if (_selectedCategory == UploadCategory.videos) {
                      _pickVideo(ImageSource.gallery);
                    } else {
                      _pickImage(ImageSource.gallery);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.photo_library,
                      size: 24,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  '${_textController.text.length}/${_getMaxLength()}',
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Pretendard',
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown(ThemeColors colors) {
    final categoryNames = {
      UploadCategory.posts: 'Posts',
      UploadCategory.photos: 'Photos',
      UploadCategory.videos: 'Videos',
      UploadCategory.tips: 'Tips',
    };

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) => Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  'Category',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Pretendard',
                    color: colors.black,
                  ),
                ),
                const SizedBox(height: 20),
                ...UploadCategory.values.map((category) {
                  final isSelected = _selectedCategory == category;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      color: isSelected ? colors.lightYellow : Colors.grey.shade400,
                    ),
                    title: Text(
                      categoryNames[category]!,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Pretendard',
                        color: colors.black,
                      ),
                    ),
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                        _textController.clear();
                        _selectedImages.clear();
                        _selectedVideo = null;
                      });
                      Get.back();
                    },
                  );
                }),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            categoryNames[_selectedCategory]!,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              fontFamily: 'Pretendard',
              color: Colors.black,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.arrow_drop_down,
            color: Colors.grey.shade600,
          ),
        ],
      ),
    );
  }
}
