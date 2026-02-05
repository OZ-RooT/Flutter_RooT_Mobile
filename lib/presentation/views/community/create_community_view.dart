import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:root_mobile/shared/styles/colors.dart';
import 'package:root_mobile/presentation/viewmodels/community/community_controller.dart';

class CreateCommunityView extends StatefulWidget {
  const CreateCommunityView({super.key});

  @override
  State<CreateCommunityView> createState() => _CreateCommunityViewState();
}

class _CreateCommunityViewState extends State<CreateCommunityView> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final CommunityController _controller = Get.find<CommunityController>();
  
  File? _selectedImage;
  double _memberLimit = 10.0;
  final List<String> _availableCategories = ['Posts', 'Photos', 'Videos', 'Tips', 'Events', 'Q&A', 'Marketplace', 'News', 'Reviews', 'Tutorials'];
  final Set<String> _selectedCategories = <String>{};
  final int _maxTitleLength = 18;
  final int _maxDescriptionLength = 45;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  int _getMemberLimitValue() {
    if (_memberLimit <= 10) return 10;
    if (_memberLimit <= 100) return 100;
    if (_memberLimit <= 200) return 200;
    if (_memberLimit <= 300) return 300;
    return _memberLimit.toInt();
  }

  String _getMemberLimitText() {
    if (_memberLimit > 300) {
      return _memberLimit.toInt().toString();
    }
    return _getMemberLimitValue().toString();
  }

  bool _isUnlimited() {
    return _memberLimit > 300;
  }

  void _onMemberLimitChanged(double value) {
    setState(() {
      _memberLimit = value;
    });
  }

  void _onMemberLimitOptionTap(int value) {
    setState(() {
      _memberLimit = value.toDouble();
    });
  }

  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        if (_selectedCategories.length < 10) {
          _selectedCategories.add(category);
        }
      }
    });
  }

  Future<void> _createCommunity() async {
    if (_titleController.text.trim().isEmpty) {
      Get.snackbar('알림', '제목을 입력해주세요', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (_titleController.text.length > _maxTitleLength) {
      Get.snackbar('알림', '제목은 최대 $_maxTitleLength자까지 입력 가능합니다', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (_descriptionController.text.length > _maxDescriptionLength) {
      Get.snackbar('알림', '설명은 최대 $_maxDescriptionLength자까지 입력 가능합니다', snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final body = <String, dynamic>{
      'name': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
    };

    final result = await _controller.createCommunity(body);
    
    if (result != null) {
      Get.back();
      Get.snackbar('성공', '커뮤니티가 생성되었습니다', snackPosition: SnackPosition.BOTTOM);
      _controller.loadMyCommunities();
    } else {
      Get.snackbar('오류', '커뮤니티 생성에 실패했습니다', snackPosition: SnackPosition.BOTTOM);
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
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Create Community',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFamily: 'Pretendard',
            color: Colors.black,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            _buildImageUpload(colors),
            const SizedBox(height: 24),
            _buildTitleField(colors),
            const SizedBox(height: 20),
            _buildDescriptionField(colors),
            const SizedBox(height: 24),
            _buildMemberLimitSection(colors),
            const SizedBox(height: 24),
            _buildCategorySection(colors),
            const SizedBox(height: 40),
            _buildCreateButton(colors),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildImageUpload(ThemeColors colors) {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: _selectedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _selectedImage!,
                  fit: BoxFit.cover,
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt,
                    size: 48,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Upload images',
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

  Widget _buildTitleField(ThemeColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Title',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: 'Pretendard',
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          maxLength: _maxTitleLength,
          decoration: InputDecoration(
            hintText: 'Clear title for your community.',
            hintStyle: TextStyle(
              fontSize: 14,
              fontFamily: 'Pretendard',
              color: Colors.grey.shade500,
            ),
            counterText: '${_titleController.text.length}/$_maxTitleLength',
            counterStyle: TextStyle(
              fontSize: 12,
              fontFamily: 'Pretendard',
              color: Colors.grey.shade600,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.lightGreen, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          style: const TextStyle(
            fontSize: 14,
            fontFamily: 'Pretendard',
            color: Colors.black,
          ),
          onChanged: (value) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildDescriptionField(ThemeColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: 'Pretendard',
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _descriptionController,
          maxLength: _maxDescriptionLength,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Describe your community in sentance',
            hintStyle: TextStyle(
              fontSize: 14,
              fontFamily: 'Pretendard',
              color: Colors.grey.shade500,
            ),
            counterText: '${_descriptionController.text.length}/$_maxDescriptionLength',
            counterStyle: TextStyle(
              fontSize: 12,
              fontFamily: 'Pretendard',
              color: Colors.grey.shade600,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.lightGreen, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          style: const TextStyle(
            fontSize: 14,
            fontFamily: 'Pretendard',
            color: Colors.black,
          ),
          onChanged: (value) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildMemberLimitSection(ThemeColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Member Limit',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'Pretendard',
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '*Set how many members can join.',
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Pretendard',
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SliderTheme(
                data: SliderThemeData(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  activeTrackColor: colors.lightGreen,
                  inactiveTrackColor: Colors.grey.shade300,
                  thumbColor: colors.lightGreen,
                ),
                child: Slider(
                  value: _memberLimit,
                  min: 10,
                  max: 400,
                  divisions: 390,
                  onChanged: _onMemberLimitChanged,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Row(
              children: [
                Text(
                  _isUnlimited() ? _getMemberLimitText() : _getMemberLimitText(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Pretendard',
                    color: Colors.black,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.edit,
                  size: 16,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildMemberLimitOption('10', 10),
            _buildMemberLimitOption('100', 100),
            _buildMemberLimitOption('200', 200),
            _buildMemberLimitOption('300', 300),
            _buildMemberLimitOption('Unlimited', 400),
          ],
        ),
      ],
    );
  }

  Widget _buildMemberLimitOption(String label, int value) {
    final currentValue = _getMemberLimitValue();
    final isSelected = (value == 10 && currentValue == 10) ||
        (value == 100 && currentValue == 100) ||
        (value == 200 && currentValue == 200) ||
        (value == 300 && currentValue == 300) ||
        (value == 400 && _isUnlimited());
    return GestureDetector(
      onTap: () => _onMemberLimitOptionTap(value),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontFamily: 'Pretendard',
          color: isSelected ? Colors.black : Colors.grey.shade600,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }

  Widget _buildCategorySection(ThemeColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Set Category',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'Pretendard',
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '*Drag to reorder or rename categories.',
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Pretendard',
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _availableCategories.map((category) {
            final isSelected = _selectedCategories.contains(category);
            return GestureDetector(
              onTap: () => _toggleCategory(category),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? _getCategoryColor(category) : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? _getCategoryColor(category) : Colors.grey.shade300,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Pretendard',
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.check,
                        size: 16,
                        color: Colors.white,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),
        Text(
          '${_selectedCategories.length}/10',
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'Pretendard',
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Posts':
        return const Color(0xFF3B82F6);
      case 'Photos':
        return const Color(0xFF10B981);
      case 'Videos':
        return const Color(0xFF8B5CF6);
      case 'Tips':
        return const Color(0xFF06B6D4);
      default:
        return const Color(0xFF6366F1);
    }
  }

  Widget _buildCreateButton(ThemeColors colors) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _createCommunity,
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.lightGreen,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 0,
        ),
        child: const Text(
          'CREATE',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: 'Pretendard',
            color: Colors.black,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
