import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:root_mobile/presentation/widgets/itemtab.dart';
import 'package:root_mobile/shared/styles/colors.dart';
import 'package:root_mobile/presentation/viewmodels/garagesale/garage_sale_controller.dart';
import 'package:root_mobile/presentation/viewmodels/product/product_controller.dart';
import 'package:root_mobile/core/network/api/image_api.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CreateView extends StatefulWidget {
  final ItemTabType tabType;

  const CreateView({super.key, required this.tabType});

  @override
  State<CreateView> createState() => _CreateViewState();
}

class _CreateViewState extends State<CreateView> {
  final GarageSaleController _garageSaleController = Get.put(
    GarageSaleController(),
  );
  final ProductController _productController = Get.put(ProductController());
  final ImageApi _imageApi = ImageApi();
  final ImagePicker _imagePicker = ImagePicker();

  LatLng? _currentLocation;
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  LatLng? _selectedLocation;
  String? _selectedLocationName;
  List<Map<String, dynamic>> _searchResults = [];
  bool _showSearchResults = false;
  Timer? _searchDebounceTimer;
  bool _showUploadForm = false;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  List<File> _selectedImages = [];
  List<File> _garageSaleProductImages = [];
  DateTime? _garageSaleDate;
  TimeOfDay? _garageSaleStartTime;
  TimeOfDay? _garageSaleEndTime;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _setDefaultLocation();
    _getCurrentLocation();
  }

  @override
  void didUpdateWidget(CreateView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabType != widget.tabType) {
      setState(() {
        _titleController.clear();
        _descriptionController.clear();
        _priceController.clear();
        _tagController.clear();
        _selectedImages.clear();
        _garageSaleProductImages.clear();
        _garageSaleDate = null;
        _garageSaleStartTime = null;
        _garageSaleEndTime = null;
      });
    }
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _searchController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _searchLocation(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _showSearchResults = false;
      });
      return;
    }

    setState(() {
      _showSearchResults = false;
    });

    final encodedQuery = Uri.encodeComponent(query);
    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/search?q=$encodedQuery&format=json&limit=10&addressdetails=1&countrycodes=au',
    );

    int retryCount = 0;
    const maxRetries = 3;

    while (retryCount < maxRetries) {
      try {
        final response = await http
            .get(url, headers: {'User-Agent': 'RooT Mobile App'})
            .timeout(Duration(seconds: 10));

        if (response.statusCode == 200) {
          final List<dynamic> results = jsonDecode(response.body);

          setState(() {
            _searchResults = results.map((result) {
              final address = result['address'] as Map<String, dynamic>?;
              final formattedName = _formatAddress(
                result['display_name'] ?? '',
                address,
              );
              return {
                'display_name': formattedName,
                'original_name': result['display_name'] ?? '',
                'lat': double.parse(result['lat'].toString()),
                'lon': double.parse(result['lon'].toString()),
              };
            }).toList();
            _showSearchResults = _searchResults.isNotEmpty;
          });
          return;
        } else {
          setState(() {
            _searchResults = [];
            _showSearchResults = false;
          });
          return;
        }
      } catch (e) {
        retryCount++;
        if (retryCount >= maxRetries) {
          print('Search error after $maxRetries retries: $e');
          setState(() {
            _searchResults = [];
            _showSearchResults = false;
          });
        } else {
          await Future.delayed(Duration(milliseconds: 500 * retryCount));
        }
      }
    }
  }

  void _selectSearchResult(Map<String, dynamic> result) {
    final location = LatLng(result['lat'], result['lon']);

    setState(() {
      _selectedLocation = location;
      _selectedLocationName = result['display_name'];
      _showSearchResults = false;
      _showUploadForm = true;
      _searchController.text = result['display_name'];
    });

    _mapController.move(location, 15.0);
  }

  String _formatAddress(String displayName, Map<String, dynamic>? address) {
    if (address == null) {
      return displayName;
    }

    final parts = <String>[];

    if (address['house_number'] != null) {
      parts.add(address['house_number'].toString());
    }

    if (address['road'] != null) {
      parts.add(address['road'].toString());
    }

    if (address['suburb'] != null) {
      parts.add(address['suburb'].toString());
    } else if (address['city'] != null) {
      parts.add(address['city'].toString());
    } else if (address['town'] != null) {
      parts.add(address['town'].toString());
    }

    if (parts.isEmpty) {
      return displayName;
    }

    return parts.join(' ');
  }

  Future<void> _getCurrentLocation() async {
    // 비동기로 실제 위치 가져오기
    Future.microtask(() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar(
          '위치 서비스 비활성화',
          '위치 서비스를 활성화해주세요.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          Get.snackbar(
            '위치 권한 필요',
            '지도를 사용하려면 위치 권한이 필요합니다.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          '위치 권한 필요',
          '설정에서 위치 권한을 허용해주세요.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 5),
      );
      final location = LatLng(position.latitude, position.longitude);
        if (mounted) {
      setState(() {
        _currentLocation = location;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
        _mapController.move(location, 15.0);
            }
      });
        }
    } catch (e) {
      print('Location error: $e');
        // 에러가 발생해도 기본 위치는 이미 표시됨
    }
    });
  }

  void _setDefaultLocation() {
    final defaultLocation = LatLng(-37.8136, 144.9631);
    if (mounted) {
    setState(() {
      _currentLocation = defaultLocation;
      });
    }
  }

  Future<void> _pickImages() async {
    final List<XFile> images = await _imagePicker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((x) => File(x.path)));
        if (_selectedImages.length > 10) {
          _selectedImages = _selectedImages.take(10).toList();
        }
      });
    }
  }

  Future<void> _pickGarageSaleProductImages() async {
    final List<XFile> images = await _imagePicker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _garageSaleProductImages.addAll(images.map((x) => File(x.path)));
      });
    }
  }

  Future<void> _selectGarageSaleDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _garageSaleDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _garageSaleDate = picked;
      });
    }
  }

  Future<void> _selectStartTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _garageSaleStartTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _garageSaleStartTime = picked;
      });
    }
  }

  Future<void> _selectEndTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _garageSaleEndTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _garageSaleEndTime = picked;
      });
    }
  }

  Future<void> _uploadProduct() async {
    if (_titleController.text.trim().isEmpty) {
      Get.snackbar('알림', '제목을 입력해주세요', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_titleController.text.length > 15) {
      Get.snackbar(
        '알림',
        '제목은 15자 이하여야 합니다',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (_descriptionController.text.length > 250) {
      Get.snackbar(
        '알림',
        '설명은 250자 이하여야 합니다',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (_priceController.text.trim().isEmpty) {
      Get.snackbar('알림', '가격을 입력해주세요', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_selectedLocation == null) {
      Get.snackbar('알림', '위치를 선택해주세요', snackPosition: SnackPosition.BOTTOM);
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

      final price = int.tryParse(
        _priceController.text.trim().replaceAll(RegExp(r'[^\d]'), ''),
      );
      if (price == null) {
        Get.snackbar(
          '알림',
          '올바른 가격을 입력해주세요',
          snackPosition: SnackPosition.BOTTOM,
        );
        setState(() {
          _isUploading = false;
        });
        return;
      }

      final body = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': price,
        'type': 0,
        'latitude': _selectedLocation!.latitude,
        'longitude': _selectedLocation!.longitude,
        if (imageIds != null && imageIds.isNotEmpty) 'imageIds': imageIds,
        if (_tagController.text.trim().isNotEmpty)
          'tags': [_tagController.text.trim()],
      };

      final result = await _productController.createProduct(body);
      if (result != null) {
        Get.back();
        Get.snackbar('성공', '상품이 업로드되었습니다', snackPosition: SnackPosition.BOTTOM);
    } else {
        Get.snackbar(
          '오류',
          '상품 업로드에 실패했습니다',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        '오류',
        '상품 업로드에 실패했습니다: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<void> _uploadGarageSale() async {
    if (_titleController.text.trim().isEmpty) {
      Get.snackbar('알림', '제목을 입력해주세요', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_titleController.text.length > 15) {
      Get.snackbar(
        '알림',
        '제목은 15자 이하여야 합니다',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (_descriptionController.text.length > 200) {
      Get.snackbar(
        '알림',
        '설명은 200자 이하여야 합니다',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (_selectedLocation == null) {
      Get.snackbar('알림', '위치를 선택해주세요', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_garageSaleDate == null ||
        _garageSaleStartTime == null ||
        _garageSaleEndTime == null) {
      Get.snackbar('알림', '날짜와 시간을 선택해주세요', snackPosition: SnackPosition.BOTTOM);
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

      final startDateTime = DateTime(
        _garageSaleDate!.year,
        _garageSaleDate!.month,
        _garageSaleDate!.day,
        _garageSaleStartTime!.hour,
        _garageSaleStartTime!.minute,
      );
      final endDateTime = DateTime(
        _garageSaleDate!.year,
        _garageSaleDate!.month,
        _garageSaleDate!.day,
        _garageSaleEndTime!.hour,
        _garageSaleEndTime!.minute,
      );

      final body = {
        'name': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'latitude': _selectedLocation!.latitude,
        'longitude': _selectedLocation!.longitude,
        'startTime': startDateTime.toIso8601String(),
        'endTime': endDateTime.toIso8601String(),
        if (imageIds != null && imageIds.isNotEmpty) 'imageIds': imageIds,
        if (_tagController.text.trim().isNotEmpty)
          'tags': [_tagController.text.trim()],
      };

      final result = await _garageSaleController.createGarageSale(body);
      if (result != null) {
        Get.back();
        Get.snackbar(
          '성공',
          '개러지세일이 업로드되었습니다',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          '오류',
          '개러지세일 업로드에 실패했습니다',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        '오류',
        '개러지세일 업로드에 실패했습니다: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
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
      body: Stack(
        children: [
          _buildMap(colors),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSearchBar(colors),
                    if (_showSearchResults) _buildSearchResults(colors),
                  ],
                ),
              ),
            ),
          ),
          if (_showUploadForm && _selectedLocation != null)
            _buildUploadBottomSheet(colors),
        ],
      ),
    );
  }

  Widget _buildUploadBottomSheet(ThemeColors colors) {
    final screenHeight = MediaQuery.of(context).size.height;
    final minTopSpace = 130.0;
    final maxSize = (screenHeight - minTopSpace) / screenHeight;

    return DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.2,
      maxChildSize: maxSize.clamp(0.0, 0.6),
      snap: true,
      snapSizes: [0.2, maxSize.clamp(0.0, 0.6)],
      builder: (context, scrollController) {
        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(color: colors.white),
              child: Column(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragUpdate: (details) {},
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.only(top: 7, bottom: 21),
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 2,
                          decoration: BoxDecoration(color: Color(0xFFD9D9D9)),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: EdgeInsets.only(
                        left: 28,
                        right: 32,
                        bottom: 30,
                        top: 17,
                      ),
                      child: widget.tabType == ItemTabType.garage
                          ? _buildGarageSaleForm(colors)
                          : _buildProductForm(colors),
                    ),
                  ),
                ],
              ),
            ),
            SvgPicture.asset('assets/svgs/map_post_background.svg'),
          ],
        );
      },
    );
  }

  Widget _buildMap(ThemeColors colors) {
    final initialCenter = _currentLocation ?? LatLng(-37.8136, 144.9631);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: 15.0,
            onMapReady: () {
              if (_currentLocation != null) {
                _mapController.move(_currentLocation!, 15.0);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
              subdomains: ['a', 'b', 'c', 'd'],
              userAgentPackageName: 'io.github.a3xhaust.root_mobile',
              maxZoom: 19,
            ),
            if (_currentLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _currentLocation!,
                    width: 27,
                    height: 43,
                    alignment: Alignment.topCenter,
                    child: SvgPicture.asset(
                      'assets/svgs/marker_current.svg',
                      allowDrawingOutsideViewBox: true,
                    ),
                  ),
                ],
              ),
            if (_selectedLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _selectedLocation!,
                    width: 27,
                    height: 43,
                    alignment: Alignment.topCenter,
                    child: SvgPicture.asset(
                      'assets/svgs/marker_current.svg',
                      allowDrawingOutsideViewBox: true,
                    ),
                  ),
                ],
              ),
          ],
        ),
        Positioned(
          bottom: 8,
          right: 8,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: colors.white.withOpacity(0.8)),
            child: Text(
              '© OpenStreetMap contributors',
              style: TextStyle(
                fontSize: 10,
                fontFamily: 'Pretendard',
                color: Colors.black87,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(ThemeColors colors) {
    return Theme(
      data: Theme.of(context).copyWith(
        textSelectionTheme: TextSelectionThemeData(
          selectionColor: colors.lightGreen.withOpacity(0.3),
          selectionHandleColor: colors.black,
          cursorColor: colors.black,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _showSearchResults
              ? SvgPicture.asset('assets/svgs/searchbar_background_result.svg')
              : SvgPicture.asset('assets/svgs/searchbar_background.svg'),
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 17, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      "assets/svgs/search.svg",
                      width: 12,
                      height: 12,
                      colorFilter: ColorFilter.mode(
                        colors.black,
                        BlendMode.srcIn,
                      ),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        cursorColor: colors.black,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12,
                          height: 14 / 12,
                          fontFamily: 'Pretendard',
                          fontWeight: FontWeight.w400,
                          color: colors.black,
                          overflow: TextOverflow.ellipsis,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search your location',
                          hintStyle: TextStyle(
                            fontSize: 12,
                            height: 14 / 12,
                            fontFamily: 'Pretendard',
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF8C8C8C),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (value) {
                          _searchDebounceTimer?.cancel();

                          if (value.trim().isEmpty) {
                            setState(() {
                              _searchResults = [];
                              _showSearchResults = false;
                            });
                          } else {
                            _searchDebounceTimer = Timer(
                              Duration(milliseconds: 500),
                              () {
                                _searchLocation(value);
                              },
                            );
                          }
                        },
                        onSubmitted: (value) {
                          if (value.trim().isNotEmpty &&
                              _searchResults.isNotEmpty) {
                            _selectSearchResult(_searchResults[0]);
                          }
                        },
                        textInputAction: TextInputAction.search,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(ThemeColors colors) {
    if (_searchResults.isEmpty || !_showSearchResults) {
      return SizedBox.shrink();
    }

    return Container(
      constraints: BoxConstraints(maxHeight: 200),
      width: 276,
      decoration: BoxDecoration(
        color: colors.white,
        border: Border(
          bottom: BorderSide(color: colors.black, width: 1),
          left: BorderSide(color: colors.black, width: 1),
          right: BorderSide(color: colors.black, width: 1),
        ),
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: _searchResults.length,
        itemBuilder: (context, index) {
          final result = _searchResults[index];
          return InkWell(
            onTap: () => _selectSearchResult(result),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 17, vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: SvgPicture.asset(
                      'assets/svgs/marker_current.svg',
                      width: 13,
                      height: 20,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      result['display_name'],
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'Pretendard',
                        fontWeight: FontWeight.w400,
                        color: colors.black,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductForm(ThemeColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        GestureDetector(
          onTap: _pickImages,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: Color(0xFFF2F2F2),
              border: Border.all(color: Color(0xFF858585), width: 1),
            ),
            child: _selectedImages.isEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset('assets/svgs/camera.svg', width: 50),
                      SizedBox(height: 4),
                      Text(
                        'Upload images',
                        style: TextStyle(
                          fontSize: 10,
                          height: 12 / 10,
                          fontFamily: 'Pretendard',
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF787878),
                        ),
                      ),
                    ],
                  )
                : Stack(
                    children: [
                      PageView.builder(
                        itemCount: _selectedImages.length,
                        itemBuilder: (context, index) {
                          return ClipRRect(
                            child: Image.file(
                              _selectedImages[index],
                              fit: BoxFit.cover,
                            ),
                          );
                        },
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedImages.clear();
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(color: Color(0xFF858585)),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        SizedBox(height: 8),
        Text(
          '${_selectedImages.length}/10',
          style: TextStyle(
            fontSize: 8,
            height: 10 / 8,
            fontFamily: 'Pretendard',
            fontWeight: FontWeight.w400,
            color: const Color(0xFF7B7B7B),
          ),
        ),
        SizedBox(height: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Title',
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 5),
            TextField(
              controller: _titleController,
              maxLength: 15,
              cursorColor: colors.black,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(left: 12, top: 12, bottom: 12),
                hintText: 'Brand, model, or main feature',
                hintStyle: TextStyle(
                  fontSize: 10,
                  height: 12 / 10,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFA4A4A4),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(
                    color: const Color(0xFF858585),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: colors.black, width: 1),
                ),
                counterText: '${_titleController.text.length}/15',
                counterStyle: TextStyle(
                  fontSize: 8,
                  height: 10 / 8,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF7B7B7B),
                ),
              ),
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        SizedBox(height: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 5),
            TextField(
              controller: _descriptionController,
              maxLength: 200,
              maxLines: null,
              textAlignVertical: TextAlignVertical.top,
              cursorColor: colors.black,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(left: 12, top: 12, bottom: 12),
                hintText: 'Describe the item in detail',
                hintStyle: TextStyle(
                  fontSize: 10,
                  height: 12 / 10,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFA4A4A4),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(
                    color: const Color(0xFF858585),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: colors.black, width: 1),
                ),
                counterText: '${_descriptionController.text.length}/200',
                counterStyle: TextStyle(
                  fontSize: 8,
                  height: 10 / 8,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF7B7B7B),
                ),
                constraints: BoxConstraints(maxHeight: 164),
                alignLabelWithHint: true,
              ),
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        SizedBox(height: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Price',
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 5),
            TextField(
              controller: _priceController,
              cursorColor: colors.black,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(left: 12, top: 12, bottom: 12),
                hintText: 'Set a price',
                hintStyle: TextStyle(
                  fontSize: 10,
                  height: 12 / 10,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFA4A4A4),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(
                    color: const Color(0xFF858585),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: colors.black, width: 1),
                ),
                prefix: Text(
                  '\$ ',
                  style: TextStyle(
                    fontSize: 13,
                    height: 16 / 13,
                    fontFamily: 'Pretendard',
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF3E3E3E),
                  ),
                ),
                counterText: '',
              ),
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        SizedBox(height: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tag',
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _tagController,
              maxLength: 15,
              cursorColor: colors.black,
              decoration: InputDecoration(
                hintText: 'Enter Keywords',
                hintStyle: TextStyle(
                  fontSize: 10,
                  height: 12 / 10,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFA4A4A4),
                ),
                counterText: '',
                border: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: const Color(0xFF858585),
                    width: 1,
                  ),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: colors.black, width: 1),
                ),
              ),
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        SizedBox(height: 20),
        if (_selectedLocationName != null) ...[
          SizedBox(height: 8),
          _buildLocationSection(_selectedLocationName!, colors),
        ],
        SizedBox(height: 52),
        GestureDetector(
          onTap: () {},
          child: SvgPicture.asset('assets/svgs/upload_btn.svg'),
        ),
        SizedBox(height: 100),
      ],
    );
  }

  Widget _buildLocationSection(String location, ThemeColors colors) {
    return Container(
      padding: EdgeInsets.all(7),
      decoration: BoxDecoration(
        border: Border.all(color: colors.black, width: 1),
      ),
      child: Row(
        children: [
          SvgPicture.asset('assets/svgs/map_icon.svg'),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Meet-up location',
                      style: TextStyle(
                        fontSize: 12,
                        height: 18 / 12,
                        fontWeight: FontWeight.w600,
                        color: colors.black,
                      ),
                    ),
                    SizedBox(width: 5),
                    SvgPicture.asset('assets/svgs/forward.svg'),
                  ],
                ),
                Text(
                  location,
                  style: TextStyle(
                    fontSize: 10,
                    height: 12 / 10,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF646464),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // TODO: Change form field
  Widget _buildGarageSaleForm(ThemeColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        GestureDetector(
          onTap: _pickImages,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: Color(0xFFF2F2F2),
              border: Border.all(color: Color(0xFF858585), width: 1),
            ),
            child: _selectedImages.isEmpty
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset('assets/svgs/camera.svg', width: 50),
                      SizedBox(height: 4),
                      Text(
                        'Upload images',
                        style: TextStyle(
                          fontSize: 10,
                          height: 12 / 10,
                          fontFamily: 'Pretendard',
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF787878),
                        ),
                      ),
                    ],
                  )
                : Stack(
                    children: [
                      PageView.builder(
                        itemCount: _selectedImages.length,
                        itemBuilder: (context, index) {
                          return ClipRRect(
                            child: Image.file(
                              _selectedImages[index],
                              fit: BoxFit.cover,
                            ),
                          );
                        },
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedImages.clear();
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(color: Color(0xFF858585)),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        SizedBox(height: 8),
        Text(
          '${_selectedImages.length}/10',
          style: TextStyle(
            fontSize: 8,
            height: 10 / 8,
            fontFamily: 'Pretendard',
            fontWeight: FontWeight.w400,
            color: const Color(0xFF7B7B7B),
          ),
        ),
        SizedBox(height: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Title',
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 5),
            TextField(
              controller: _titleController,
              maxLength: 15,
              cursorColor: colors.black,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(left: 12, top: 12, bottom: 12),
                hintText: 'Brand, model, or main feature',
                hintStyle: TextStyle(
                  fontSize: 10,
                  height: 12 / 10,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFA4A4A4),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(
                    color: const Color(0xFF858585),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: colors.black, width: 1),
                ),
                counterText: '${_titleController.text.length}/15',
                counterStyle: TextStyle(
                  fontSize: 8,
                  height: 10 / 8,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF7B7B7B),
                ),
              ),
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        SizedBox(height: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 5),
            TextField(
              controller: _descriptionController,
              maxLength: 200,
              maxLines: null,
              textAlignVertical: TextAlignVertical.top,
              cursorColor: colors.black,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(left: 12, top: 12, bottom: 12),
                hintText: 'Describe the item in detail',
                hintStyle: TextStyle(
                  fontSize: 10,
                  height: 12 / 10,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFA4A4A4),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(
                    color: const Color(0xFF858585),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: colors.black, width: 1),
                ),
                counterText: '${_descriptionController.text.length}/200',
                counterStyle: TextStyle(
                  fontSize: 8,
                  height: 10 / 8,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF7B7B7B),
                ),
                constraints: BoxConstraints(maxHeight: 164),
                alignLabelWithHint: true,
              ),
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        SizedBox(height: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Price',
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 5),
            TextField(
              controller: _priceController,
              cursorColor: colors.black,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(left: 12, top: 12, bottom: 12),
                hintText: 'Set a price',
                hintStyle: TextStyle(
                  fontSize: 10,
                  height: 12 / 10,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFA4A4A4),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(
                    color: const Color(0xFF858585),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: colors.black, width: 1),
                ),
                prefix: Text(
                  '\$ ',
                  style: TextStyle(
                    fontSize: 13,
                    height: 16 / 13,
                    fontFamily: 'Pretendard',
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF3E3E3E),
                  ),
                ),
                counterText: '',
              ),
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        SizedBox(height: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tag',
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _tagController,
              maxLength: 15,
              cursorColor: colors.black,
              decoration: InputDecoration(
                hintText: 'Enter Keywords',
                hintStyle: TextStyle(
                  fontSize: 10,
                  height: 12 / 10,
                  fontFamily: 'Pretendard',
                  fontWeight: FontWeight.w400,
                  color: Color(0xFFA4A4A4),
                ),
                counterText: '',
                border: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: const Color(0xFF858585),
                    width: 1,
                  ),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderRadius: BorderRadius.zero,
                  borderSide: BorderSide(color: colors.black, width: 1),
                ),
              ),
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Pretendard',
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        SizedBox(height: 20),
        if (_selectedLocationName != null) ...[
          SizedBox(height: 8),
          _buildLocationSection(_selectedLocationName!, colors),
        ],
        SizedBox(height: 52),
        GestureDetector(
          onTap: () {},
          child: SvgPicture.asset('assets/svgs/upload_btn.svg'),
        ),
        SizedBox(height: 100),
      ],
    );
  }
}
