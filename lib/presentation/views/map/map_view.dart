import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:root_mobile/presentation/widgets/itemtab.dart';
import 'package:root_mobile/shared/styles/colors.dart';
import 'package:root_mobile/presentation/viewmodels/garagesale/garage_sale_controller.dart';
import 'package:root_mobile/presentation/viewmodels/product/product_controller.dart';
import 'package:root_mobile/core/models/product/product_list_response.dart';
import 'package:root_mobile/presentation/widgets/map_marker_info_card.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class MapView extends StatefulWidget {
  final ItemTabType tabType;

  const MapView({super.key, required this.tabType});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final GarageSaleController _garageSaleController = Get.put(
    GarageSaleController(),
  );
  final ProductController _productController = Get.put(ProductController());
  Map<String, dynamic>? _selectedListing;
  LatLng? _currentLocation;
  final MapController _mapController = MapController();
  int? _selectedMarkerId;
  final TextEditingController _searchController = TextEditingController();
  LatLng? _searchedLocation;
  List<Map<String, dynamic>> _searchResults = [];
  bool _showSearchResults = false;
  Timer? _searchDebounceTimer;

  @override
  void initState() {
    super.initState();
    _loadListings();
    _getCurrentLocation();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleSelectedProductId();
      _handleSelectedGarageSaleId();
    });

    ever(_productController.products, (_) {
      _handleSelectedProductId();
    });

    ever(_garageSaleController.garageSales, (_) {
      _handleSelectedGarageSaleId();
    });
  }

  void _handleSelectedProductId() {
    final productId = _productController.selectedProductIdForMap.value;
    if (productId == null) return;

    final products = _productController.products;
    if (products.isEmpty) return;

    ProductListResponse product;
    try {
      product = products.firstWhere((p) => p.id == productId && p.type == 0);
    } catch (e) {
      return;
    }

    final lat = -37.8136 + (product.id % 10) * 0.01;
    final lng = 144.9631 + (product.id % 10) * 0.01;
    final location = LatLng(lat, lng);

    setState(() {
      _selectedMarkerId = product.id;
      _selectedListing = {
        'id': product.id,
        'name': product.title,
        'ownerName': product.seller.name,
        'ownerAvatarUrl': product.seller.profileImageUrl,
        'description': product.description ?? '',
        'price': product.price.toDouble(),
        'imageUrl': product.thumbnailUrl,
        'createdAt': product.createdAt,
        'location': null,
        'lat': lat,
        'lng': lng,
        'type': 'product',
      };
    });

    Future.delayed(Duration(milliseconds: 300), () {
      _mapController.move(location, 15.0);
    });

    _productController.selectedProductIdForMap.value = null;
  }

  void _handleSelectedGarageSaleId() {
    final garageSaleId = _garageSaleController.selectedGarageSaleIdForMap.value;
    if (garageSaleId == null) return;

    final garageSales = _garageSaleController.garageSales;
    if (garageSales.isEmpty) return;

    try {
      final garageSale = garageSales.firstWhere((gs) => gs.id == garageSaleId);
      final location = LatLng(garageSale.latitude, garageSale.longitude);

      setState(() {
        _selectedMarkerId = garageSale.id;
        _selectedListing = {
          'id': garageSale.id,
          'name': garageSale.name,
          'ownerName': garageSale.owner.name,
          'ownerAvatarUrl': garageSale.owner.profileImageUrl,
          'description': garageSale.description ?? '',
          'imageUrl': garageSale.imageUrl,
          'createdAt': garageSale.createdAt,
          'location': garageSale.location,
          'lat': garageSale.latitude,
          'lng': garageSale.longitude,
          'type': 'garage',
        };
      });

      Future.delayed(Duration(milliseconds: 300), () {
        _mapController.move(location, 15.0);
      });

      _garageSaleController.selectedGarageSaleIdForMap.value = null;
    } catch (e) {
      return;
    }
  }

  @override
  void didUpdateWidget(MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabType != widget.tabType) {
      setState(() {
        _selectedListing = null;
        _selectedMarkerId = null;
      });
      _loadListings();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleSelectedProductId();
      _handleSelectedGarageSaleId();
    });
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _searchController.dispose();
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
      _searchedLocation = location;
      _showSearchResults = false;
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
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setDefaultLocation();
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
          _setDefaultLocation();
          Get.snackbar(
            '위치 권한 필요',
            '지도를 사용하려면 위치 권한이 필요합니다.',
            snackPosition: SnackPosition.BOTTOM,
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _setDefaultLocation();
        Get.snackbar(
          '위치 권한 필요',
          '설정에서 위치 권한을 허용해주세요.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      );
      final location = LatLng(position.latitude, position.longitude);
      if (mounted) {
        setState(() {
          _currentLocation = location;
        });
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.move(location, 15.0);
      });
    } catch (e) {
      print('Location error: $e');
      _setDefaultLocation();
    }
  }

  void _setDefaultLocation() {
    final defaultLocation = LatLng(-37.8136, 144.9631);
    if (mounted) {
      setState(() {
        _currentLocation = defaultLocation;
      });
    }
  }

  void _loadListings() {
    if (widget.tabType == ItemTabType.garage) {
      _garageSaleController.loadGarageSales();
    } else {
      _productController.loadProducts();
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
          if (_selectedListing != null) _buildDraggableBottomSheet(colors),
        ],
      ),
    );
  }

  Widget _buildDraggableBottomSheet(ThemeColors colors) {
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
                      child: _buildListingCard(colors),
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
            minZoom: 5.0,
            maxZoom: 19.0,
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
              tileProvider: NetworkTileProvider(),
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
            if (_searchedLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _searchedLocation!,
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
            Obx(() {
              if (widget.tabType == ItemTabType.garage) {
                final garageSales = _garageSaleController.garageSales;
                return MarkerLayer(
                  markers: garageSales.map((gs) {
                    final isSelected = _selectedMarkerId == gs.id;
                    return Marker(
                      point: LatLng(gs.latitude, gs.longitude),
                      height: isSelected ? 50 : 30,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (_selectedMarkerId == gs.id) {
                                  _selectedMarkerId = null;
                                  _selectedListing = null;
                                } else {
                                  _selectedMarkerId = gs.id;
                                  _selectedListing = {
                                    'id': gs.id,
                                    'name': gs.name,
                                    'ownerName': gs.owner.name,
                                    'ownerAvatarUrl': gs.owner.profileImageUrl,
                                    'description':
                                        gs.description ??
                                        'We\'re clearing out a wide variety of gently used items...',
                                    'imageUrl': gs.imageUrl,
                                    'location': gs.location,
                                    'createdAt': gs.createdAt,
                                    'lat': gs.latitude,
                                    'lng': gs.longitude,
                                    'type': 'garage',
                                  };
                                }
                              });
                            },
                            child: SvgPicture.asset(
                              'assets/svgs/marker_garagesale.svg',
                              width: 19,
                              height: 19,
                              allowDrawingOutsideViewBox: true,
                            ),
                          ),
                          SizedBox(height: 5),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: isSelected ? 3 : 1,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.black : Colors.white,
                              border: Border.all(
                                color: Colors.black,
                                width: isSelected ? 0 : 1.2,
                              ),
                            ),
                            child: Text(
                              gs.name,
                              style: TextStyle(
                                fontSize: 8,
                                fontFamily: 'Pretendard',
                                fontWeight: FontWeight.w600,
                                height: 10 / 8,
                                color: isSelected
                                    ? colors.lightBlue
                                    : colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              } else {
                final products = _productController.products;
                return MarkerLayer(
                  markers: products.where((p) => p.type == 0).map((p) {
                    final isSelected = _selectedMarkerId == p.id;
                    final lat = -37.8136 + (p.id % 10) * 0.01;
                    final lng = 144.9631 + (p.id % 10) * 0.01;
                    return Marker(
                      point: LatLng(lat, lng),
                      width: isSelected ? 300.0 : 40.0,
                      height: isSelected ? 50 : 19,
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                if (_selectedMarkerId == p.id) {
                                  _selectedMarkerId = null;
                                  _selectedListing = null;
                                } else {
                                  _selectedMarkerId = p.id;
                                  _selectedListing = {
                                    'id': p.id,
                                    'name': p.title,
                                    'ownerName': p.seller.name,
                                    'ownerAvatarUrl': p.seller.profileImageUrl,
                                    'description': p.description ?? '',
                                    'price': p.price.toDouble(),
                                    'imageUrl': p.thumbnailUrl,
                                    'createdAt': p.createdAt,
                                    'location': null,
                                    'lat': lat,
                                    'lng': lng,
                                    'type': 'product',
                                  };
                                }
                              });
                            },
                            child: SvgPicture.asset(
                              'assets/svgs/marker_trade.svg',
                              width: 19,
                              height: 19,
                              allowDrawingOutsideViewBox: true,
                            ),
                          ),
                          if (isSelected) ...[
                            SizedBox(height: 5),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(color: colors.black),
                              child: Text(
                                p.title,
                                style: TextStyle(
                                  fontSize: 10,
                                  height: 12 / 10,
                                  fontFamily: 'Pretendard',
                                  fontWeight: FontWeight.w600,
                                  color: colors.lightYellow,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                );
              }
            }),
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

  Widget _buildListingCard(ThemeColors colors) {
    if (_selectedListing == null) return SizedBox.shrink();

    final listing = _selectedListing!;
    final imageUrl = listing['imageUrl'] as String?;
    final fullImageUrl = _fullImageUrl(imageUrl);

    return MapMarkerInfoCard(
      ownerName: listing['ownerName'] as String,
      ownerAvatarUrl: listing['ownerAvatarUrl'] as String?,
      description: listing['description'] as String,
      imageUrl: fullImageUrl,
      createdAt: listing['createdAt'] as DateTime? ?? DateTime.now(),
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
