import 'package:flutter/material.dart' hide Badge;
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:root_mobile/presentation/widgets/badge.dart';
import 'package:root_mobile/presentation/widgets/used_item_card.dart';
import 'package:root_mobile/presentation/widgets/image_carousel.dart';
import '../../viewmodels/garagesale/garage_sale_controller.dart';
import '../../viewmodels/main_page_controller.dart';
import '../../widgets/itemtab.dart';
import '../../../shared/styles/colors.dart';
import '../product/product_detail_view.dart';
import '../common/not_found_page.dart';

class GarageSaleDetailView extends StatefulWidget {
  final int garageSaleId;

  const GarageSaleDetailView({super.key, required this.garageSaleId});

  @override
  State<GarageSaleDetailView> createState() => _GarageSaleDetailViewState();
}

class _GarageSaleDetailViewState extends State<GarageSaleDetailView> {
  static const double _horizontalPadding = 30.0;
  static const double _imageHeight = 400.0;
  static const double _titleSectionPadding = 20.0;
  static const double _titleSectionVerticalPadding = 16.0;
  static const double _verticalPadding = 11.0;
  static const double _sellerAvatarSize = 24.0;
  static const double _sellerNameSpacing = 7.0;
  static const double _descriptionTopPadding = 19.0;
  static const double _descriptionSpacing = 9.0;
  static const double _locationSectionPadding = 7.0;
  static const double _tagSpacing = 8.0;
  static const double _forSaleTopSpacing = 66.0;
  static const double _productsTopSpacing = 16.0;
  static const double _productsBadgeSpacing = 11.0;
  static const double _productsRowSpacing = 12.0;
  static const double _bottomSpacing = 32.0;
  static const int _productsPerRow = 5;

  final ValueNotifier<bool> _showAppBarBackground = ValueNotifier<bool>(false);
  late final GarageSaleController _controller;

  String? _fullImageUrl(String? url) {
    if (url == null) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    final base = dotenv.env['BASE_URL'] ?? '';
    if (base.isEmpty) return url;
    if (url.startsWith('/')) return base + url;
    return '$base/$url';
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.bottom],
    );
    _controller = Get.put(GarageSaleController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadGarageSaleDetail(widget.garageSaleId);
    });
  }

  @override
  void dispose() {
    _showAppBarBackground.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return Scaffold(
      backgroundColor: colors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      ),
      body: Stack(
        children: [
          Obx(() {
            if (_controller.isLoading.value &&
                _controller.garageSaleDetail.value == null) {
              return Center(
                child: CircularProgressIndicator(color: colors.lightGreen),
              );
            }

            final detail = _controller.garageSaleDetail.value;
            if (detail == null && !_controller.isLoading.value) {
              return NotFoundPage(message: '존재하지 않는 게시물입니다');
            }

            if (detail == null) {
              return const SizedBox.shrink();
            }

            final garageSale = detail.garageSale;
            final imageUrls = garageSale.imageUrls.isNotEmpty
                ? garageSale.imageUrls
                    .map((url) => _fullImageUrl(url))
                    .where((url) => url != null)
                    .cast<String>()
                    .toList()
                : (garageSale.imageUrl != null
                    ? [_fullImageUrl(garageSale.imageUrl)!]
                    : ['https://picsum.photos/400/400?random=${garageSale.id}']);

            return NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification notification) {
                if (notification is ScrollUpdateNotification) {
                  final shouldShow = notification.metrics.pixels > _imageHeight;
                  if (shouldShow != _showAppBarBackground.value) {
                    _showAppBarBackground.value = shouldShow;
                  }
                }
                return false;
              },
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImageSection(imageUrls),
                    _buildTitleSection(garageSale, _controller, colors),
                    _buildSellerSection(garageSale, colors),
                    SizedBox(height: _descriptionSpacing),
                    _buildDescriptionSection(garageSale, colors),
                    SizedBox(height: 25),
                    _buildLocationSection(garageSale, colors),
                    SizedBox(height: 12),
                    _buildTagsSection(garageSale, colors),
                    SizedBox(height: _forSaleTopSpacing),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: _horizontalPadding,
                      ),
                      child: Badge(name: "For Sale"),
                    ),
                    SizedBox(height: _productsTopSpacing),
                    _buildProductsSection(detail, colors),
                    SizedBox(height: _bottomSpacing),
                  ],
                ),
              ),
            );
          }),
          ValueListenableBuilder<bool>(
            valueListenable: _showAppBarBackground,
            builder: (context, showBackground, child) {
              return Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: AnimatedOpacity(
                  opacity: showBackground ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: Container(height: 100, color: colors.black),
                ),
              );
            },
          ),
          Positioned(
            top: 30,
            left: 15,
            child: ValueListenableBuilder<bool>(
              valueListenable: _showAppBarBackground,
              builder: (context, showBackground, child) {
                return IconButton(
                  icon: TweenAnimationBuilder<Color?>(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    tween: ColorTween(
                      begin: showBackground ? Colors.white : colors.black,
                      end: showBackground ? colors.black : Colors.white,
                    ),
                    builder: (context, color, child) {
                      return SvgPicture.asset(
                        'assets/svgs/back.svg',
                        colorFilter: ColorFilter.mode(
                          color ?? Colors.white,
                          BlendMode.srcIn,
                        ),
                      );
                    },
                  ),
                  onPressed: () => Get.back(),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Obx(() {
        final detail = _controller.garageSaleDetail.value;
        if (detail == null) {
          return const SizedBox.shrink();
        }
        return _buildBottomSection(detail.garageSale, colors);
      }),
    );
  }

  Widget _buildImageSection(List<String> imageUrls) {
    return ImageCarousel(
      imageUrls: imageUrls,
      height: _imageHeight,
    );
  }

  Widget _buildTitleSection(
    dynamic garageSale,
    GarageSaleController controller,
    ThemeColors colors,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: _titleSectionPadding,
        vertical: _titleSectionVerticalPadding,
      ),
      color: colors.black,
      child: Row(
        children: [
          Expanded(
            child: Text(
              garageSale.name,
              style: _textStyle(
                fontSize: 20,
                lineHeight: 1.0,
                fontWeight: FontWeight.w700,
                color: colors.white,
              ),
            ),
          ),
          Obx(() {
            final isFavorite = controller.isFavorite.value;
            return GestureDetector(
              onTap: () {
                final garageSaleId = garageSale.id;
                controller.toggleFavorite(garageSaleId);
              },
              child: SizedBox(
                width: 18,
                height: 16,
                child: SvgPicture.asset(
                  isFavorite
                      ? 'assets/svgs/heart_fill.svg'
                      : 'assets/svgs/heart.svg',
                  fit: BoxFit.contain,
                  colorFilter: isFavorite
                      ? ColorFilter.mode(colors.lightGreen, BlendMode.srcIn)
                      : null,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSellerSection(dynamic garageSale, ThemeColors colors) {
    return Padding(
      padding: EdgeInsets.only(
        left: _horizontalPadding,
        top: _descriptionTopPadding,
      ),
      child: Row(
        children: [
          _buildSellerAvatar(garageSale.owner.profileImageUrl, colors),
          SizedBox(width: _sellerNameSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  garageSale.owner.name,
                  style: _textStyle(
                    fontSize: 16,
                    lineHeight: 15 / 16,
                    fontWeight: FontWeight.w500,
                    color: colors.black,
                  ),
                ),
                Text(
                  'root',
                  style: _textStyle(
                    fontSize: 12,
                    lineHeight: 14 / 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF717171),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSellerAvatar(String? profileImageUrl, ThemeColors colors) {
    return ClipRRect(
      child: Container(
        width: _sellerAvatarSize,
        height: _sellerAvatarSize,
        decoration: BoxDecoration(
          border: Border.all(color: colors.black, width: 1),
          color: colors.black,
        ),
        child: profileImageUrl != null
            ? Image.network(
                _fullImageUrl(profileImageUrl) ?? '',
                width: _sellerAvatarSize,
                height: _sellerAvatarSize,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }
                  return Container(
                    width: _sellerAvatarSize,
                    height: _sellerAvatarSize,
                    color: Colors.grey.shade300,
                  );
                },
                errorBuilder: (context, error, stackTrace) =>
                    _buildAvatarPlaceholder(colors),
              )
            : _buildAvatarPlaceholder(colors),
      ),
    );
  }

  Widget _buildAvatarPlaceholder(ThemeColors colors) {
    return Icon(Icons.person, color: colors.white, size: 20);
  }

  Widget _buildDescriptionSection(dynamic garageSale, ThemeColors colors) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (garageSale.description != null &&
              garageSale.description!.isNotEmpty)
            Text(
              garageSale.description!,
              style: _textStyle(
                fontSize: 14,
                lineHeight: 20 / 14,
                fontWeight: FontWeight.w400,
                color: colors.black,
              ),
            ),
          SizedBox(height: _descriptionSpacing),
          Text(
            _formatDate(garageSale.createdAt),
            style: _textStyle(
              fontSize: 8,
              lineHeight: 10 / 8,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF696969),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection(dynamic garageSale, ThemeColors colors) {
    return Padding(
      padding: EdgeInsets.only(left: _horizontalPadding, right: 15),
      child: GestureDetector(
        onTap: () {
          _controller.selectedGarageSaleIdForMap.value = garageSale.id;
          
          try {
            final mainPageController = Get.find<MainPageController>();
            mainPageController.setCurrentTabType(ItemTabType.garage);
            mainPageController.setCurrentIndex(3);
          } catch (e) {
            Get.back();
          }
        },
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: _locationSectionPadding,
            horizontal: 10,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: colors.black, width: 1),
          ),
          child: Row(
            children: [
              SvgPicture.asset('assets/svgs/map_icon.svg', width: 36, height: 36),
              SizedBox(width: 10),
              Expanded(
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Garage Sale location',
                              style: _textStyle(
                                fontSize: 12,
                                lineHeight: 18 / 12,
                                fontWeight: FontWeight.w600,
                                color: colors.black,
                              ),
                            ),
                            SizedBox(width: 5),
                            SvgPicture.asset(
                              'assets/svgs/forward.svg',
                              colorFilter: ColorFilter.mode(
                                Color(0xFF646464),
                                BlendMode.srcIn,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          garageSale.location ?? 'Location not available',
                          style: _textStyle(
                            fontSize: 10,
                            lineHeight: 12 / 10,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF646464),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(width: 10),
                    Container(width: 0.5, height: 27, color: Color(0xFF646464)),
                    SizedBox(width: 10),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SvgPicture.asset('assets/svgs/calendar.svg'),
                            SizedBox(width: 8),
                            Text(
                              '${(garageSale.startTime as DateTime).month}/${(garageSale.startTime as DateTime).day} - ${(garageSale.endTime as DateTime).month}/${(garageSale.endTime as DateTime).day}',
                              style: TextStyle(
                                fontFamily: 'Pretendard',
                                fontSize: 8,
                                height: 10 / 8,
                                color: colors.black,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6),
                        Row(
                          children: [
                            SvgPicture.asset('assets/svgs/clock.svg'),
                            SizedBox(width: 8),
                            Text(
                              '${(garageSale.startTime as DateTime).hour}:${(garageSale.startTime as DateTime).minute} - ${(garageSale.endTime as DateTime).hour}:${(garageSale.endTime as DateTime).minute}',
                              style: TextStyle(
                                fontFamily: 'Pretendard',
                                fontSize: 8,
                                height: 10 / 8,
                                color: colors.black,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTagsSection(dynamic garageSale, ThemeColors colors) {
    if (garageSale.tags == null || garageSale.tags.isEmpty) {
      return const SizedBox.shrink();
    }

    final tags = garageSale.tags as List<String>;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Wrap(
        spacing: _tagSpacing,
        runSpacing: _tagSpacing,
        children: tags.map<Widget>((tag) => _buildTag(tag, colors)).toList(),
      ),
    );
  }

  Widget _buildProductsSection(dynamic detail, ThemeColors colors) {
    if (detail.products.isEmpty) {
      return Container(
        height: 150,
        alignment: Alignment.center,
        child: Text(
          '등록된 상품이 없습니다',
          style: _textStyle(
            fontSize: 14,
            lineHeight: 1.0,
            fontWeight: FontWeight.w400,
            color: Colors.grey.shade600,
          ),
        ),
      );
    }

    final rows = <List<dynamic>>[];
    for (int i = 0; i < detail.products.length; i += _productsPerRow) {
      final end = (i + _productsPerRow < detail.products.length)
          ? i + _productsPerRow
          : detail.products.length;
      rows.add(detail.products.sublist(i, end));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: _productsBadgeSpacing),
        ...List.generate(rows.length, (rowIndex) {
          final row = rows[rowIndex];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (rowIndex > 0) SizedBox(height: _productsRowSpacing),
              SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: row.map((product) {
                    final imageUrl = product.thumbnailUrl != null
                        ? _fullImageUrl(product.thumbnailUrl)
                        : null;

                    return Padding(
                      padding: EdgeInsets.only(right: _productsRowSpacing),
                      child: GestureDetector(
                        onTap: () {
                          Get.to(
                            () => ProductDetailView(productId: product.id),
                          );
                        },
                        child: UsedItemCard(
                          title: product.title,
                          price: product.price.toDouble(),
                          sale: product.sale,
                          image: Image.network(
                            imageUrl ?? 'https://picsum.photos/200',
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child;
                              }
                              return Container(
                                width: 123,
                                height: 123,
                                color: Colors.grey.shade300,
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 123,
                                  height: 123,
                                  color: Colors.grey.shade300,
                                  child: Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                          ),
                          postedDate: product.createdAt,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  TextStyle _textStyle({
    required double fontSize,
    required double lineHeight,
    required FontWeight fontWeight,
    required Color color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      height: lineHeight,
      fontWeight: fontWeight,
      fontFamily: 'Pretendard',
      color: color,
    );
  }

  Widget _buildTag(String tag, ThemeColors colors) {
    return Container(
      padding: const EdgeInsets.only(left: 4, right: 6, top: 2, bottom: 2),
      decoration: const BoxDecoration(color: Color(0xFFD9D9D9)),
      child: Text(
        tag,
        style: _textStyle(
          fontSize: 10,
          lineHeight: 12 / 10,
          fontWeight: FontWeight.w500,
          color: colors.black,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()}y ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()}mo ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  String _calculateDDay(DateTime startTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(startTime.year, startTime.month, startTime.day);
    final difference = start.difference(today).inDays;

    if (difference > 0) {
      return 'D-$difference';
    } else if (difference == 0) {
      return 'D-Day';
    } else {
      return 'D+${-difference}';
    }
  }

  Widget _buildBottomSection(dynamic garageSale, ThemeColors colors) {
    final dDay = _calculateDDay(garageSale.startTime);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: _horizontalPadding,
        vertical: _verticalPadding,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.black, width: 2)),
        color: colors.white,
      ),
      child: Row(
        children: [
          Text(
            dDay,
            style: _textStyle(
              fontSize: 28,
              lineHeight: 33 / 28,
              fontWeight: FontWeight.w600,
              color: colors.black,
            ),
          ),
          Spacer(),
          GestureDetector(
            onTap: () {},
            child: SvgPicture.asset('assets/svgs/chatting_btn.svg'),
          ),
        ],
      ),
    );
  }
}
