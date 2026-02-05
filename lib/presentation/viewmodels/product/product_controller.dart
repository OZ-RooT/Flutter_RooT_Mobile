import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../core/network/api/product_repository.dart';
import '../../../core/models/product/product_response.dart';
import '../../../core/models/product/product_list_response.dart';
import '../../../core/models/product/page_product_list_response.dart';
import '../../../core/network/api/token_storage.dart';
import '../../../core/data/dummy_data.dart';

class ProductController extends GetxController {
  final ProductRepository _repo = ProductRepository();

  var isLoading = false.obs;
  var error = ''.obs;
  var product = Rxn<ProductResponse>();
  var products = <ProductListResponse>[].obs;
  var pageData = Rxn<PageProductListResponse>();
  var isFavorite = false.obs;
  var selectedProductIdForMap = Rxn<int>();
  int? _loadingProductId;

  Future<void> loadProduct(int id) async {
    if (_loadingProductId == id && isLoading.value) {
      return;
    }

    _loadingProductId = id;
    product.value = null;
    isLoading.value = true;
    error.value = '';
    try {
      final result = await _repo.getProduct(id);
      if (result != null) {
        product.value = result;
        isFavorite.value = result.isFavorite ?? false;
      } else {
        product.value = DummyData.getDummyProductResponse(id);
        isFavorite.value = false;
      }
    } catch (e) {
        product.value = DummyData.getDummyProductResponse(id);
      isFavorite.value = false;
    } finally {
      isLoading.value = false;
      _loadingProductId = null;
    }
  }


  Future<void> loadProducts({int? type, int? page, int? limit}) async {
    isLoading.value = true;
    error.value = '';
    try {
      final result = await _repo.getProducts(
        type: type,
        page: page,
        limit: limit,
      );
      if (result != null) {
        pageData.value = result;
        if (page != null && page > 0) {
          products.addAll(result.content);
        } else {
          products.value = result.content;
        }
      }
    } catch (e) {
      error.value = '오류가 발생했습니다: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadUsedProducts({
    int? page,
    int? limit,
    String? sortBy,
    String? sortDir,
  }) async {
    isLoading.value = true;
    error.value = '';
    try {
      final result = await _repo.getUsedProducts(
        page: page,
        limit: limit,
        sortBy: sortBy,
        sortDir: sortDir,
      );
      if (result != null) {
        pageData.value = result;
        if (page != null && page > 0) {
          products.addAll(result.content);
        } else {
          products.value = result.content;
        }
      }
    } catch (e) {
      error.value = '오류가 발생했습니다: ${e.toString()}';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFavorite(int productId) async {
    final isDummyMode = dotenv.env['DUMMY_MODE']?.toLowerCase() == 'true';

    isFavorite.value = !isFavorite.value;

    if (isDummyMode) {
      return;
    }

    if (TokenStorage.accessToken == null) {
      error.value = '로그인이 필요합니다';
      isFavorite.value = !isFavorite.value;
      return;
    }

    try {
      final success = await _repo.toggleFavorite(productId);
      if (success) {
        if (product.value?.id == productId) {
          await loadProduct(productId);
        }
      } else {
        isFavorite.value = !isFavorite.value;
      }
    } catch (e) {
      error.value = '오류가 발생했습니다: ${e.toString()}';
      isFavorite.value = !isFavorite.value;
    }
  }

  Future<bool> deleteProduct(int id) async {
    isLoading.value = true;
    error.value = '';
    try {
      final success = await _repo.deleteProduct(id);
      if (success) {
        products.removeWhere((p) => p.id == id);
        if (product.value?.id == id) {
          product.value = null;
        }
      }
      isLoading.value = false;
      return success;
    } catch (e) {
      error.value = '오류가 발생했습니다: ${e.toString()}';
      isLoading.value = false;
      return false;
    }
  }

  Future<void> loadSimilarProducts(
    int productId, {
    int? page,
    int? limit,
  }) async {
    error.value = '';
    try {
      final result = await _repo.getSimilarProducts(
        productId,
        page: page,
        limit: limit,
      );
      if (result != null) {
        if (page != null && page > 0) {
          products.addAll(result.content);
        } else {
          products.value = result.content;
        }
      } else {
        products.value = [];
      }
    } catch (e) {
      error.value = '오류가 발생했습니다: ${e.toString()}';
      products.value = [];
    }
  }

  Future<ProductResponse?> createProduct(Map<String, dynamic> body) async {
    isLoading.value = true;
    error.value = '';
    try {
      final result = await _repo.createProduct(body);
      if (result != null) {
        products.insert(0, ProductListResponse.fromProduct(result));
      }
      isLoading.value = false;
      return result;
    } catch (e) {
      error.value = '오류가 발생했습니다: ${e.toString()}';
      isLoading.value = false;
      return null;
    }
  }
}
