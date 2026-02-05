import 'package:get/get.dart';
import '../../../core/network/api/token_storage.dart';
import '../../../core/network/api/recommendation_api.dart';
import '../../../core/models/product/product_list_response.dart';
import '../../../core/models/garagesale/garage_sale_list_response.dart';

class RecommendationController extends GetxController {
  final RecommendationApi _api = RecommendationApi();

  var isLoadingTags = false.obs;
  var isLoadingRecommendedProducts = false.obs;
  var isLoadingTrendingProducts = false.obs;
  var isLoadingRecommendedGarageSales = false.obs;
  var isLoadingTrendingGarageSales = false.obs;

  var popularTags = <String>[].obs;
  var recommendedProducts = <ProductListResponse>[].obs;
  var trendingProducts = <ProductListResponse>[].obs;
  var recommendedGarageSales = <GarageSaleListResponse>[].obs;
  var trendingGarageSales = <GarageSaleListResponse>[].obs;

  Future<void> loadAllRecommendations({required bool isTradeTab}) async {
    await loadPopularTags(isTradeTab: isTradeTab);
    
    if (isTradeTab) {
      if (TokenStorage.accessToken != null) {
        await loadRecommendedProducts();
      }
      await loadTrendingProducts();
    } else {
      if (TokenStorage.accessToken != null) {
        await loadRecommendedGarageSales();
      }
    }
  }

  Future<void> loadPopularTags({required bool isTradeTab}) async {
    isLoadingTags.value = true;
    try {
      final tags = isTradeTab
          ? await _api.getPopularProductTags(limit: 12)
          : await _api.getPopularGarageSaleTags(limit: 12);
      popularTags.value = tags;
    } catch (e) {
      popularTags.value = [];
    } finally {
      isLoadingTags.value = false;
    }
  }

  Future<void> loadRecommendedProducts() async {
    isLoadingRecommendedProducts.value = true;
    try {
      final products = await _api.getRecommendedProducts(page: 1, limit: 10);
      recommendedProducts.value = products;
    } catch (e) {
      recommendedProducts.value = [];
    } finally {
      isLoadingRecommendedProducts.value = false;
    }
  }

  Future<void> loadTrendingProducts() async {
    isLoadingTrendingProducts.value = true;
    try {
      final products = await _api.getTrendingProducts(page: 1, limit: 10);
      trendingProducts.value = products;
    } catch (e) {
      trendingProducts.value = [];
    } finally {
      isLoadingTrendingProducts.value = false;
    }
  }

  Future<void> loadRecommendedGarageSales() async {
    isLoadingRecommendedGarageSales.value = true;
    try {
      final garageSales = await _api.getRecommendedGarageSales(page: 1, limit: 20);
      recommendedGarageSales.value = garageSales;
    } catch (e) {
      recommendedGarageSales.value = [];
    } finally {
      isLoadingRecommendedGarageSales.value = false;
    }
  }
}
