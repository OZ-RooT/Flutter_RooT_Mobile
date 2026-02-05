import 'package:flutter/material.dart' hide Badge;
import 'package:get/get.dart';
import 'package:root_mobile/presentation/widgets/itemtab.dart';
import 'package:root_mobile/presentation/widgets/used_item_card.dart';
import 'package:root_mobile/presentation/widgets/tag.dart';
import 'package:root_mobile/presentation/widgets/badge.dart';
import 'package:root_mobile/presentation/widgets/garage_sale_card.dart';
import 'package:root_mobile/shared/styles/colors.dart';
import 'package:root_mobile/presentation/viewmodels/product/product_controller.dart';
import 'package:root_mobile/core/network/api/token_storage.dart';
import 'package:root_mobile/presentation/viewmodels/recommendation/recommendation_controller.dart';
import 'package:root_mobile/presentation/viewmodels/garagesale/garage_sale_controller.dart';
import 'package:root_mobile/core/models/product/product_list_response.dart';
import 'package:root_mobile/core/models/garagesale/garage_sale_list_response.dart';

class HomeView extends StatefulWidget {
  final ItemTabType tabType;

  const HomeView({super.key, required this.tabType});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  static const double _horizontalPadding = 30.0;
  static const double _garageSaleHorizontalPadding = 43.0;
  static const double _tagSpacing = 8.0;
  static const double _sectionSpacing = 30.0;
  static const double _cardSpacing = 12.0;
  static const double _badgeTopSpacing = 11.0;
  static const double _bannerTopSpacing = 22.0;

  final Set<int> _selectedTagIndices = {};
  final Set<int> _favoriteProductIds = <int>{};
  late final ProductController _productController;
  late final RecommendationController _recommendationController;

  @override
  void initState() {
    super.initState();
    _productController = Get.put(ProductController());
    Get.put(GarageSaleController());
    _recommendationController = Get.put(RecommendationController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void didUpdateWidget(HomeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabType != widget.tabType) {
      setState(() {
        _selectedTagIndices.clear();
      });
      _loadData();
    }
  }

  void _onTagTap(int index) {
    setState(() {
      if (_selectedTagIndices.contains(index)) {
        _selectedTagIndices.remove(index);
      } else {
        _selectedTagIndices.add(index);
      }
    });
  }

  List<ProductListResponse> _filterProductsByTags(
    List<ProductListResponse> products,
  ) {
    if (_selectedTagIndices.isEmpty) {
      return products;
    }

    final popularTags = _recommendationController.popularTags;
    final selectedTags = _selectedTagIndices
        .where((index) => index >= 0 && index < popularTags.length)
        .map((index) => popularTags[index].toLowerCase())
        .toSet();

    if (selectedTags.isEmpty) {
      return products;
    }

    return products.where((product) {
      final productTags = product.tags
          .map((tag) => tag.replaceFirst('#', '').toLowerCase())
          .toSet();
      return selectedTags.every(
        (selectedTag) => productTags.contains(selectedTag),
      );
    }).toList();
  }

  List<GarageSaleListResponse> _filterGarageSalesByTags(
    List<GarageSaleListResponse> garageSales,
  ) {
    if (_selectedTagIndices.isEmpty) {
      return garageSales;
    }

    final popularTags = _recommendationController.popularTags;
    final selectedTags = _selectedTagIndices
        .where((index) => index >= 0 && index < popularTags.length)
        .map((index) => popularTags[index].toLowerCase())
        .toSet();

    if (selectedTags.isEmpty) {
      return garageSales;
    }

    return garageSales.where((garageSale) {
      final garageSaleTags = garageSale.tags
          .map((tag) => tag.replaceFirst('#', '').toLowerCase())
          .toSet();
      return selectedTags.every(
        (selectedTag) => garageSaleTags.contains(selectedTag),
      );
    }).toList();
  }

  Future<void> _loadData() async {
    await _recommendationController.loadAllRecommendations(
      isTradeTab: widget.tabType == ItemTabType.trade,
    );
  }

  void _onFavoriteTap(int productId) {
    if (TokenStorage.accessToken == null) {
      Get.snackbar('알림', '로그인이 필요합니다', snackPosition: SnackPosition.BOTTOM);
      return;
    }
    setState(() {
      if (_favoriteProductIds.contains(productId)) {
        _favoriteProductIds.remove(productId);
      } else {
        _favoriteProductIds.add(productId);
      }
    });
    _productController.toggleFavorite(productId);
  }

  String _getProductImageUrl(ProductListResponse product) {
    if (product.thumbnailUrl != null && product.thumbnailUrl!.isNotEmpty) {
      return product.thumbnailUrl!;
    }
    
    final title = product.title.toLowerCase().replaceAll(' ', '');
    final tags = product.tags.map((t) => t.replaceFirst('#', '').toLowerCase()).toList();
    final allKeywords = [title, ...tags].join(' ');
    
    final imageId = (product.id * 1000 + allKeywords.hashCode).abs() % 1000;
    return 'https://picsum.photos/200/200?random=$imageId';
  }

  Image _buildProductImage(String imageUrl) {
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            Container(
              width: 123,
              height: 123,
              color: Colors.grey.shade300,
            ),
      );
    }
    return Image.network(
      imageUrl,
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
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColors.of(context);

    return Container(
      color: colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 130),
            widget.tabType == ItemTabType.trade
                ? _buildTradeContent()
                : _buildGarageContent(),
            const SizedBox(height: 130),
          ],
        ),
      ),
    );
  }

  Widget _buildTradeContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTagSection(),
        const SizedBox(height: _sectionSpacing),
        if (TokenStorage.accessToken != null) ...[
          _buildRecommendedSection(),
          const SizedBox(height: _sectionSpacing),
        ],
        const SizedBox(height: _bannerTopSpacing),
        Image.asset('assets/images/banner.png'),
        const SizedBox(height: _sectionSpacing),
        _bulidTrendingSection(),
      ],
    );
  }

  GarageSaleRating _getGarageSaleRating(int? rating) {
    if (rating == null) return GarageSaleRating.sprout;
    if (rating >= 100) return GarageSaleRating.root;
    if (rating >= 50) return GarageSaleRating.tree;
    return GarageSaleRating.sprout;
  }

  Widget _buildTagSection() {
    return Obx(() {
      if (_recommendationController.isLoadingTags.value &&
          _recommendationController.popularTags.isEmpty) {
        return Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      if (_recommendationController.popularTags.isEmpty) {
        return SizedBox.shrink();
      }

      final tags = _recommendationController.popularTags;
      return _buildTagRows(tags);
    });
  }

  Widget _buildTagRows(List<String> tags) {
    final halfLength = (tags.length / 2).ceil();
    final firstRowTags = tags.sublist(0, halfLength);
    final secondRowTags = tags.length > halfLength
        ? tags.sublist(halfLength)
        : <String>[];

    final colors = ThemeColors.of(context);
    final selectedColor = widget.tabType == ItemTabType.garage
        ? colors.lightBlue
        : null;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(firstRowTags.length, (i) {
              final index = i;
              final tag = firstRowTags[i];
              return Padding(
                padding: EdgeInsets.only(right: _tagSpacing),
                child: Tag(
                  name: tag,
                  isSelected: _selectedTagIndices.contains(index),
                  selectedColor: selectedColor,
                  image: Image.network(
                    'https://picsum.photos/28/24?random=$index',
                    width: 31.84,
                    height: 27.29,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 31.84,
                      height: 27.29,
                      color: Colors.grey.shade300,
                      child: Icon(
                        Icons.image_not_supported,
                        size: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                  onTap: () => _onTagTap(index),
                ),
              );
            }),
          ),
          const SizedBox(height: _tagSpacing),
          if (secondRowTags.isNotEmpty)
            Row(
              children: List.generate(secondRowTags.length, (i) {
                final index = halfLength + i;
                final tag = secondRowTags[i];
                return Padding(
                  padding: EdgeInsets.only(right: _tagSpacing),
                  child: Tag(
                    name: tag,
                    isSelected: _selectedTagIndices.contains(index),
                    selectedColor: selectedColor,
                    image: Image.network(
                      'https://picsum.photos/28/24?random=$index',
                      width: 31.84,
                      height: 27.29,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 31.84,
                        height: 27.29,
                        color: Colors.grey.shade300,
                        child: Icon(
                          Icons.image_not_supported,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    onTap: () => _onTagTap(index),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildRecommendedSection() {
    return Obx(() {
      if (_recommendationController.isLoadingRecommendedProducts.value &&
          _recommendationController.recommendedProducts.isEmpty) {
        return Container(
          height: 200,
          padding: const EdgeInsets.only(left: _horizontalPadding),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      final allProducts = _recommendationController.recommendedProducts;
      final products = _filterProductsByTags(allProducts);

      if (products.isEmpty) {
        if (_selectedTagIndices.isNotEmpty && allProducts.isNotEmpty) {
          return Padding(
            padding: const EdgeInsets.only(
              left: _horizontalPadding,
              top: _badgeTopSpacing,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Badge(name: "Recommend"),
                const SizedBox(height: _badgeTopSpacing),
                Text(
                  'There are no products matching the selected tags.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Pretendard',
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }
        return SizedBox.shrink();
      }

      final itemsRow1 = products.sublist(
        0,
        5 < products.length ? 5 : products.length,
      );
      final itemsRow2 = products.length > 5
          ? products.sublist(5)
          : <ProductListResponse>[];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: _horizontalPadding),
            child: Badge(name: "Recommend"),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: _horizontalPadding,
                  top: _badgeTopSpacing,
                  right: _horizontalPadding,
                ),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(itemsRow1.length, (index) {
                    final product = itemsRow1[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: _cardSpacing),
                      child: UsedItemCard(
                        title: product.title,
                        price: product.price,
                        image: _buildProductImage(_getProductImageUrl(product)),
                        postedDate: product.createdAt,
                        sale: product.sale,
                        isFavorite: _favoriteProductIds.contains(product.id),
                        onFavoriteTap: () => _onFavoriteTap(product.id),
                        onTap: () {
                          Get.toNamed('/product/${product.id}');
                        },
                      ),
                    );
                  }),
                ),
              ),
              if (itemsRow2.isNotEmpty) ...[
                const SizedBox(height: 12),
                SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    left: _horizontalPadding,
                    top: _badgeTopSpacing,
                    right: _horizontalPadding,
                  ),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(itemsRow2.length, (index) {
                      final product = itemsRow2[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: _cardSpacing),
                        child: UsedItemCard(
                          title: product.title,
                          price: product.price,
                          image: Image.network(
                            product.thumbnailUrl ?? 'https://picsum.photos/200',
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
                          sale: product.sale,
                          isFavorite: _favoriteProductIds.contains(product.id),
                          onFavoriteTap: () => _onFavoriteTap(product.id),
                          onTap: () {
                            Get.toNamed('/product/${product.id}');
                          },
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ],
          ),
        ],
      );
    });
  }

  Widget _bulidTrendingSection() {
    return Obx(() {
      if (_recommendationController.isLoadingTrendingProducts.value &&
          _recommendationController.trendingProducts.isEmpty) {
        return Container(
          height: 200,
          padding: const EdgeInsets.only(left: _horizontalPadding),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      final allProducts = _recommendationController.trendingProducts;
      final products = _filterProductsByTags(allProducts);

      if (products.isEmpty) {
        if (_selectedTagIndices.isNotEmpty && allProducts.isNotEmpty) {
          return Padding(
            padding: const EdgeInsets.only(
              left: _horizontalPadding,
              top: _badgeTopSpacing,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Badge(name: "Trending"),
                const SizedBox(height: _badgeTopSpacing),
                Text(
                  'There are no products matching the selected tags.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Pretendard',
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }
        return SizedBox.shrink();
      }

      final itemsRow1 = products.sublist(
        0,
        5 < products.length ? 5 : products.length,
      );
      final itemsRow2 = products.length > 5
          ? products.sublist(5)
          : <ProductListResponse>[];

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: _horizontalPadding),
            child: Badge(name: "Trending"),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: _horizontalPadding,
                  top: _badgeTopSpacing,
                  right: _horizontalPadding,
                ),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(itemsRow1.length, (index) {
                    final product = itemsRow1[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: _cardSpacing),
                      child: UsedItemCard(
                        title: product.title,
                        price: product.price,
                        image: _buildProductImage(_getProductImageUrl(product)),
                        postedDate: product.createdAt,
                        sale: product.sale,
                        isFavorite: _favoriteProductIds.contains(product.id),
                        onFavoriteTap: () => _onFavoriteTap(product.id),
                        onTap: () {
                          Get.toNamed('/product/${product.id}');
                        },
                      ),
                    );
                  }),
                ),
              ),
              if (itemsRow2.isNotEmpty) ...[
                const SizedBox(height: 12),
                SingleChildScrollView(
                  padding: const EdgeInsets.only(
                    left: _horizontalPadding,
                    top: _badgeTopSpacing,
                    right: _horizontalPadding,
                  ),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(itemsRow2.length, (index) {
                      final product = itemsRow2[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: _cardSpacing),
                        child: UsedItemCard(
                          title: product.title,
                          price: product.price,
                          image: Image.network(
                            product.thumbnailUrl ?? 'https://picsum.photos/200',
                            fit: BoxFit.cover,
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
                          sale: product.sale,
                          isFavorite: _favoriteProductIds.contains(product.id),
                          onFavoriteTap: () => _onFavoriteTap(product.id),
                          onTap: () {
                            Get.toNamed('/product/${product.id}');
                          },
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ],
          ),
        ],
      );
    });
  }

  Widget _buildGarageContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTagSection(),
        const SizedBox(height: _sectionSpacing),
        _buildRecommendedGarageSalesSection(),
      ],
    );
  }

  Widget _buildRecommendedGarageSalesSection() {
    return Obx(() {
      if (_recommendationController.isLoadingRecommendedGarageSales.value &&
          _recommendationController.recommendedGarageSales.isEmpty) {
        return Container(
          height: 200,
          padding: const EdgeInsets.symmetric(
            horizontal: _garageSaleHorizontalPadding,
          ),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      final allGarageSales = _recommendationController.recommendedGarageSales;
      final garageSales = _filterGarageSalesByTags(allGarageSales);

      if (garageSales.isEmpty) {
        if (_selectedTagIndices.isNotEmpty && allGarageSales.isNotEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _garageSaleHorizontalPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: _badgeTopSpacing),
                Text(
                  'There are no garage sales matching the selected tags.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'Pretendard',
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }
        return SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _garageSaleHorizontalPadding,
              vertical: _badgeTopSpacing,
            ),
            child: Column(
              children: garageSales.map((garageSale) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: GarageSaleCard(
                    title: garageSale.name,
                    ownerName: garageSale.owner.name,
                    rating: _getGarageSaleRating(garageSale.owner.rating),
                    imageUrl:
                        garageSale.imageUrl ??
                        'https://picsum.photos/308/181?random=${garageSale.id}',
                    description:
                        garageSale.description ??
                        'A collection of pre-owned items in great condition. Fair prices, honest listings, and smoo',
                    ownerAvatarUrl:
                        garageSale.owner.profileImageUrl ??
                        'https://picsum.photos/50?random=${garageSale.owner.id}',
                    onTap: () {
                      Get.toNamed('/garage-sale/${garageSale.id}');
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    });
  }
}
