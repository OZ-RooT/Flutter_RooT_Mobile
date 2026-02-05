import 'package:flutter/material.dart' hide Badge;
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:root_mobile/presentation/widgets/badge.dart';
import 'package:root_mobile/presentation/widgets/used_item_card.dart';
import 'package:root_mobile/presentation/widgets/image_carousel.dart';
import 'package:root_mobile/core/models/product/product_list_response.dart';
import '../../viewmodels/product/product_controller.dart';
import '../../viewmodels/main_page_controller.dart';
import '../../widgets/itemtab.dart';
import '../../../shared/styles/colors.dart';
import '../common/not_found_page.dart';

class ProductDetailView extends StatefulWidget {
  final int productId;

  const ProductDetailView({super.key, required this.productId});

  @override
  State<ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<ProductDetailView> {
  static const double _horizontalPadding = 30.0;
  static const double _verticalPadding = 11.0;
  static const double _imageHeight = 400.0;
  static const double _priceSectionPadding = 30.0;
  static const double _priceSectionVerticalPadding = 18.0;
  static const double _sellerAvatarSize = 24.0;
  static const double _sellerNameSpacing = 7.0;
  static const double _descriptionTopPadding = 19.0;
  static const double _descriptionSpacing = 9.0;
  static const double _locationSectionPadding = 7.0;
  static const double _tagSpacing = 8.0;
  static const double _similarItemsTopSpacing = 66.0;
  static const double _similarItemsBadgeSpacing = 11.0;
  static const double _similarItemsRowSpacing = 12.0;
  static const double _bottomSpacing = 32.0;
  static const int _similarItemsPerRow = 5;

  final ValueNotifier<bool> _showAppBarBackground = ValueNotifier<bool>(false);
  late final ProductController _controller;

  String? _fullImageUrl(String? url) {
    if (url == null) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    if (url.startsWith('assets/')) return url;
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
    _controller = Get.put(ProductController());
    Future.microtask(() {
      _controller.loadProduct(widget.productId);
      _controller.loadSimilarProducts(widget.productId, page: 1, limit: 5);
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
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
      ),
      body: Stack(
        children: [
          Obx(() {
            if (_controller.isLoading.value &&
                _controller.product.value == null) {
              return Center(
                child: CircularProgressIndicator(color: colors.lightGreen),
              );
            }

            final product = _controller.product.value;
            if (product == null && !_controller.isLoading.value) {
              return NotFoundPage(message: '존재하지 않는 게시물입니다');
            }

            if (product == null) {
              return const SizedBox.shrink();
            }

            final imageUrls = product.imageUrls
                .map((url) => _fullImageUrl(url))
                .where((url) => url != null)
                .cast<String>()
                .toList();
            
            if (imageUrls.isEmpty) {
              final title = product.title.toLowerCase();
              final tags = product.tags.map((t) => t.replaceFirst('#', '').toLowerCase()).toList();
              final allKeywords = [title, ...tags].join(' ');
              final imageId = (product.id * 1000 + allKeywords.hashCode).abs() % 1000;
              imageUrls.add('https://picsum.photos/400/400?random=$imageId');
            }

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
                    Stack(
                      children: [
                        _buildImageSection(imageUrls),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: _buildTitleSection(
                            product,
                            _controller,
                            colors,
                          ),
                        ),
                        if (product.sale != null)
                          Positioned(
                            left: 12,
                            bottom: 50,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.lightPink,
                              ),
                              child: Text(
                                '${(((product.price) - (product.sale ?? 0)) / product.price * 100).round()}%  SALE!',
                                style: TextStyle(
                                  fontSize: 18,
                                  height: 21 / 18,
                                  fontFamily: 'Pretendard',
                                  fontWeight: FontWeight.w800,
                                  color: colors.black,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    _buildSellerSection(product, colors),
                    SizedBox(height: _descriptionSpacing),
                    _buildDescriptionSection(product, colors),
                    SizedBox(height: 25),
                    _buildLocationSection(product, colors),
                    SizedBox(height: 12),
                    _buildTagsSection(product, colors),
                    SizedBox(height: _similarItemsTopSpacing),
                    _buildSimilarProductsSection(_controller, colors),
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
                  child: Container(height: 80, color: colors.black),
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
                  icon: SvgPicture.asset(
                    'assets/svgs/back.svg',
                    colorFilter: ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                  onPressed: () => Get.back(),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Obx(() {
        final product = _controller.product.value;
        if (product == null) {
          return const SizedBox.shrink();
        }
        return _buildBottomSection(product, colors);
      }),
    );
  }

  Widget _buildBottomSection(dynamic product, ThemeColors colors) {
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
            '\$${product.price}',
            style: _textStyle(
              fontSize: 28,
              lineHeight: 33 / 28,
              fontWeight: FontWeight.w600,
              color: colors.black,
            ),
          ),
          if (product.sale != null) ...[
            SizedBox(width: 8),
            Text(
              '\$${product.sale}',
              style: TextStyle(
                fontSize: 22,
                height: 26 / 22,
                fontWeight: FontWeight.w300,
                color: Color(0xFF575757),
                decoration: TextDecoration.lineThrough,
                decorationColor: Color(0xFF575757),
                decorationThickness: 1.0,
              ),
            ),
          ],
          Spacer(),
          SvgPicture.asset('assets/svgs/chatting_btn.svg'),
        ],
      ),
    );
  }

  Widget _buildImageSection(List<String> imageUrls) {
    return Column(
      children: [
        ImageCarousel(imageUrls: imageUrls, height: _imageHeight),
        SizedBox(height: 58),
      ],
    );
  }

  Widget _buildTitleSection(
    dynamic product,
    ProductController controller,
    ThemeColors colors,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: _priceSectionPadding,
        vertical: _priceSectionVerticalPadding,
      ),
      color: colors.black,
      child: Row(
        children: [
          Text(
            product.title,
            style: _textStyle(
              fontSize: 24,
              lineHeight: 22 / 24,
              fontWeight: FontWeight.w500,
              color: colors.white,
            ),
          ),
          Spacer(),
          Obx(() {
            final isFavorite = controller.isFavorite.value;
            return GestureDetector(
              onTap: () {
                final productId = product.id;
                controller.toggleFavorite(productId);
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

  Widget _buildSellerSection(dynamic product, ThemeColors colors) {
    return Padding(
      padding: EdgeInsets.only(
        left: _horizontalPadding,
        top: _descriptionTopPadding,
      ),
      child: Row(
        children: [
          _buildSellerAvatar(product.seller.profileImageUrl, colors),
          SizedBox(width: _sellerNameSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.seller.name,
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

  Widget _buildDescriptionSection(dynamic product, ThemeColors colors) {
    return Padding(
      padding: EdgeInsets.only(left: _horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.body != null && product.body!.isNotEmpty)
            Text(
              product.body!,
              style: _textStyle(
                fontSize: 14,
                lineHeight: 20 / 14,
                fontWeight: FontWeight.w400,
                color: colors.black,
              ),
            ),
          SizedBox(height: _descriptionSpacing),
          Text(
            _formatDate(product.createdAt),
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

  Widget _buildLocationSection(dynamic product, ThemeColors colors) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: GestureDetector(
        onTap: () {
          _controller.selectedProductIdForMap.value = product.id;

          try {
            final mainPageController = Get.find<MainPageController>();
            mainPageController.setCurrentTabType(ItemTabType.trade);
            mainPageController.setCurrentIndex(3);
          } catch (e) {
            Get.back();
          }
        },
        child: Container(
          padding: EdgeInsets.all(_locationSectionPadding),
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
                          style: _textStyle(
                            fontSize: 12,
                            lineHeight: 18 / 12,
                            fontWeight: FontWeight.w600,
                            color: colors.black,
                          ),
                        ),
                        SizedBox(width: 5),
                        SvgPicture.asset('assets/svgs/forward.svg'),
                      ],
                    ),
                    Text(
                      product.location ?? 'Location not available',
                      style: _textStyle(
                        fontSize: 10,
                        lineHeight: 1.0,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF646464),
                      ),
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

  Widget _buildTagsSection(dynamic product, ThemeColors colors) {
    final tags = product.tags as List<String>;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Wrap(
        spacing: _tagSpacing,
        runSpacing: _tagSpacing,
        children: tags.map<Widget>((tag) => _buildTag(tag, colors)).toList(),
      ),
    );
  }

  Widget _buildSimilarProductsSection(
    ProductController controller,
    ThemeColors colors,
  ) {
    return Obx(() {
      final similarProducts = controller.products
          .where((p) => p.id != widget.productId)
          .toList();

      if (similarProducts.isEmpty && !controller.isLoading.value) {
        return const SizedBox.shrink();
      }

      final rows = <List<ProductListResponse>>[];
      for (int i = 0; i < similarProducts.length; i += _similarItemsPerRow) {
        final end = (i + _similarItemsPerRow < similarProducts.length)
            ? i + _similarItemsPerRow
            : similarProducts.length;
        rows.add(similarProducts.sublist(i, end));
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: _horizontalPadding),
            child: const Badge(name: 'Similar Items'),
          ),
          SizedBox(height: _similarItemsBadgeSpacing),
          ...List.generate(rows.length, (rowIndex) {
            final row = rows[rowIndex];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (rowIndex > 0) SizedBox(height: _similarItemsRowSpacing),
                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: _horizontalPadding,
                    vertical: 11,
                  ),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: row.map((similarProduct) {
                      return Padding(
                        padding: EdgeInsets.only(
                          right: _similarItemsRowSpacing,
                        ),
                        child: UsedItemCard(
                          title: similarProduct.title,
                          price: similarProduct.price.toDouble(),
                          sale: similarProduct.sale,
                          image: Image.network(
                            () {
                              if (similarProduct.thumbnailUrl != null && similarProduct.thumbnailUrl!.isNotEmpty) {
                                return similarProduct.thumbnailUrl!;
                              }
                              final title = similarProduct.title.toLowerCase();
                              final tags = similarProduct.tags.map((t) => t.replaceFirst('#', '').toLowerCase()).toList();
                              final allKeywords = [title, ...tags].join(' ');
                              final imageId = (similarProduct.id * 1000 + allKeywords.hashCode).abs() % 1000;
                              return 'https://picsum.photos/200/200?random=$imageId';
                            }(),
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
                          postedDate: similarProduct.createdAt,
                          isFavorite: false,
                          onFavoriteTap: () {},
                          onTap: () {
                            Get.toNamed('/product/${similarProduct.id}');
                          },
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
    });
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
}
